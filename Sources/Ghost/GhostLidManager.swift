import Foundation
import GhostSecurity
import ServiceManagement
import Security

@MainActor
final class GhostLidManager {
    static let service = SMAppService.daemon(plistName: LidIdentity.label + ".plist")
    private var connection: NSXPCConnection?
    private var pending: UUID?
    private var timeout: Task<Void, Never>?

    static func authorize() -> String? {
        var requirement: SecRequirement?
        var code: SecCode?
        guard SecRequirementCreateWithString(LidIdentity.client as CFString, [], &requirement) == errSecSuccess,
              SecCodeCopySelf([], &code) == errSecSuccess, let code, let requirement,
              SecCodeCheckValidity(code, [], requirement) == errSecSuccess else {
            return "El modo tapa cerrada requiere la versión oficial firmada de Ghost."
        }
        do {
            if service.status == .notRegistered { try service.register() }
            if service.status == .requiresApproval {
                SMAppService.openSystemSettingsLoginItems()
                return "Autoriza el servicio de Ghost en Ítems de inicio y vuelve a activar la opción."
            }
            guard service.status == .enabled else { return "No se pudo iniciar el servicio de Ghost." }
            return nil
        } catch { return "No se pudo registrar el servicio: \(error.localizedDescription)" }
    }

    // Única operación heredada. Nunca crea permisos ni activa el modo antiguo.
    static func restoreLegacy() -> Bool {
        let key = "lidSleepDisabledByGhost"
        guard UserDefaults.standard.bool(forKey: key) else { return true }
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/sudo")
        task.arguments = ["-n", "/usr/bin/pmset", "-a", "disablesleep", "0"]
        task.standardInput = FileHandle.nullDevice
        guard (try? task.run()) != nil else { return false }
        task.waitUntilExit()
        guard task.terminationStatus == 0 else { return false }
        UserDefaults.standard.removeObject(forKey: key)
        return true
    }

    func disconnect() {
        pending = nil
        timeout?.cancel()
        connection?.invalidate()
        connection = nil
    }

    enum Operation: Equatable { case acquire, release, migrate }

    func update(_ operation: Operation, completion: @escaping @MainActor (Bool) -> Void) {
        guard pending == nil else { return }
        let id = UUID()
        pending = id
        let finish: @MainActor (Bool) -> Void = { [weak self] ok in
            guard let self, self.pending == id else { return }
            self.pending = nil
            self.timeout?.cancel()
            if !ok || operation != .acquire { self.disconnect() }
            completion(ok)
        }
        if connection == nil {
            let link = NSXPCConnection(machServiceName: LidIdentity.label, options: .privileged)
            link.setCodeSigningRequirement(LidIdentity.server)
            link.remoteObjectInterface = NSXPCInterface(with: LidRPC.self)
            link.resume()
            connection = link
        }
        timeout = Task {
            do { try await Task.sleep(nanoseconds: 8_000_000_000) } catch { return }
            finish(false)
        }
        let proxy = connection?.remoteObjectProxyWithErrorHandler { _ in
            Task { @MainActor in finish(false) }
        } as? LidRPC
        let reply: (Bool) -> Void = { ok in Task { @MainActor in finish(ok) } }
        switch operation {
        case .migrate: proxy?.migrateLegacy(reply: reply)
        case .acquire, .release: proxy?.request(operation == .acquire, reply: reply)
        }
    }
}
