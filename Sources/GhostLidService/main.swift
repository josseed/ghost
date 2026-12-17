import Foundation
import GhostSecurity
import SystemConfiguration

private let queue = DispatchQueue(label: LidIdentity.label)
private var lease = LidLease()

private enum Energy {
    static let marker = URL(fileURLWithPath: LidIdentity.marker)

    static func disabled() -> Bool? {
        let task = Process(), pipe = Pipe()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        task.arguments = ["-g"]
        task.standardOutput = pipe
        guard (try? task.run()) != nil else { return nil }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        task.waitUntilExit()
        guard task.terminationStatus == 0, !data.isEmpty else { return nil }
        for line in String(decoding: data, as: UTF8.self).split(separator: "\n") {
            let fields = line.split(whereSeparator: \.isWhitespace)
            if fields.first == "SleepDisabled" {
                guard fields.count == 2, ["0", "1"].contains(fields[1]) else { return nil }
                return fields[1] == "1"
            }
        }
        return false // macOS puede omitir el campo cuando está desactivado.
    }

    static func set(_ value: Bool) -> Bool {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        task.arguments = ["-a", "disablesleep", value ? "1" : "0"]
        guard (try? task.run()) != nil else { return false }
        task.waitUntilExit()
        return task.terminationStatus == 0 && disabled() == value
    }

    static func acquire() -> Bool {
        guard disabled() == false else { return false }
        do {
            try Data("Ghost\n".utf8).write(to: marker, options: .withoutOverwriting)
        } catch { return false }
        guard set(true) else { _ = restore(); return false }
        return true
    }

    static func restore() -> Bool {
        guard FileManager.default.fileExists(atPath: marker.path) else { return true }
        guard set(false) else { return false }
        return unlink(marker.path) == 0
    }

    static func migrate(user: String) -> Bool {
        let path = LidIdentity.legacy
        var st = stat()
        guard lstat(path, &st) == 0 else { return errno == ENOENT }
        guard st.st_uid == 0, st.st_mode == S_IFREG | 0o440, st.st_size < 1024,
              let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
              LidIdentity.matchesLegacy(data, user: user), disabled() == false else { return false }
        return unlink(path) == 0
    }
}

private final class Session: NSObject, LidRPC {
    let id = UUID()
    let uid: uid_t
    private var closed = false
    init(uid: uid_t) { self.uid = uid }

    func close() {
        queue.async { [self] in
            closed = true
            _ = lease.release(id, restore: Energy.restore)
        }
    }

    private var consoleUser: String? {
        var console: uid_t = 0
        let name = SCDynamicStoreCopyConsoleUser(nil, &console, nil) as String?
        return uid == console && uid != 0 ? name : nil
    }

    func migrateLegacy(reply: @escaping (Bool) -> Void) {
        queue.async { [self] in
            guard !closed, lease.owner == nil, let user = consoleUser else { reply(false); return }
            reply(Energy.migrate(user: user))
        }
    }

    func request(_ enabled: Bool, reply: @escaping (Bool) -> Void) {
        queue.async { [self] in
            guard !closed else { reply(false); return }
            if !enabled {
                reply(lease.release(id, restore: Energy.restore))
                return
            }
            guard let name = consoleUser else { reply(false); return }
            reply(lease.renew(id, now: ProcessInfo.processInfo.systemUptime) {
                Energy.migrate(user: name) && Energy.acquire()
            })
        }
    }
}

private final class Listener: NSObject, NSXPCListenerDelegate {
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection connection: NSXPCConnection) -> Bool {
        let session = Session(uid: connection.effectiveUserIdentifier)
        connection.exportedInterface = NSXPCInterface(with: LidRPC.self)
        connection.exportedObject = session
        connection.invalidationHandler = { session.close() }
        connection.interruptionHandler = { session.close() }
        connection.resume()
        return true
    }
}

guard geteuid() == 0 else { exit(EXIT_FAILURE) }
signal(SIGTERM, SIG_IGN)
let termination = DispatchSource.makeSignalSource(signal: SIGTERM, queue: queue)
termination.setEventHandler {
    _ = Energy.restore()
    exit(EXIT_SUCCESS)
}
_ = Energy.restore()
termination.resume()
let timer = DispatchSource.makeTimerSource(queue: queue)
timer.schedule(deadline: .now() + 5, repeating: 5)
timer.setEventHandler {
    lease.expire(now: ProcessInfo.processInfo.systemUptime, restore: Energy.restore)
    if lease.owner == nil { _ = Energy.restore() }
}
timer.resume()
private let delegate = Listener()
let listener = NSXPCListener(machServiceName: LidIdentity.label)
listener.setConnectionCodeSigningRequirement(LidIdentity.client)
listener.delegate = delegate
listener.resume()
dispatchMain()
