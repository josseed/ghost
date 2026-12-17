import Foundation

public enum ExternalAction: Equatable {
    case view
    case confirm(String)
    case reject

    public static func parse(_ url: URL) -> Self {
        guard url.absoluteString.utf8.count <= 512, url.scheme?.lowercased() == "ghost",
              let parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
              parts.user == nil, parts.password == nil, parts.port == nil, parts.fragment == nil,
              parts.path.isEmpty || parts.path == "/", let command = parts.host?.lowercased()
        else { return .reject }
        if ["on", "enable", "start"].contains(command) {
            guard let items = parts.queryItems else { return .confirm("Mantener el Mac despierto sin límite") }
            guard items.count == 1, let item = items.first, ["minutes", "hours"].contains(item.name),
                  let raw = item.value, let amount = Double(raw), amount.isFinite, amount > 0
            else { return .reject }
            let minutes = amount * (item.name == "hours" ? 60 : 1)
            guard minutes >= 1, minutes <= 43200, minutes.rounded() == minutes else { return .reject }
            return .confirm("Mantener el Mac despierto durante \(Int(minutes)) min")
        }
        guard parts.query == nil else { return .reject }
        switch command {
        case "settings", "preferences", "menu", "show", "status", "refresh": return .view
        case "login-on": return .confirm("Abrir Ghost al iniciar sesión")
        case "login-off": return .confirm("Quitar Ghost del inicio de sesión")
        case "quit": return .confirm("Cerrar Ghost")
        case "prepare-uninstall": return .confirm("Retirar los servicios de Ghost y cerrar la app para desinstalarla")
        case "off", "disable", "stop": return .confirm("Terminar la sesión manual")
        case "toggle": return .confirm("Alternar la sesión manual")
        case "sleep", "ghost", "dark", "screen-off", "curtain", "toggle-ghost":
            return .confirm("Cambiar el modo Ghost, que puede ocultar la pantalla y bloquear la sesión según tus ajustes")
        case "wake", "screen-on": return .confirm("Despertar la pantalla y retirar la cortina")
        case "sonambulo-on", "sleepwalker-on", "sonambulo-off", "sleepwalker-off", "toggle-sonambulo", "toggle-sleepwalker":
            return .confirm("Cambiar el modo Sonámbulo (pantalla encendida)")
        case "lid-on": return .confirm("Impedir que el Mac duerma con la tapa cerrada y migrar el permiso antiguo si existe")
        case "lid-off": return .confirm("Restaurar el reposo con la tapa cerrada")
        case "toggle-lid": return .confirm("Alternar el reposo con la tapa cerrada y migrar el permiso antiguo si corresponde")
        default: return .reject
        }
    }
}

public enum PrivateStatus {
    public static func write(_ content: String, to url: URL) throws {
        let dir = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true,
                                                attributes: [.posixPermissions: 0o700])
        let fd = open(dir.path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
        guard fd >= 0 else { throw POSIXError(.EACCES) }
        defer { close(fd) }
        var st = stat()
        guard fstat(fd, &st) == 0, st.st_uid == geteuid(), fchmod(fd, 0o700) == 0 else {
            throw POSIXError(.EACCES)
        }
        let name = ".status-" + UUID().uuidString
        let tmp = openat(fd, name, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0o600)
        guard tmp >= 0 else { throw POSIXError(.EACCES) }
        defer { close(tmp); unlinkat(fd, name, 0) }
        try FileHandle(fileDescriptor: tmp, closeOnDealloc: false).write(contentsOf: Data(content.utf8))
        guard renameat(fd, name, fd, url.lastPathComponent) == 0 else { throw POSIXError(.EIO) }
    }
}
