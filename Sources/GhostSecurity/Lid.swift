import Foundation

public enum LidIdentity {
    public static let label = "com.kutamma.ghost.lid"
    public static let marker = "/private/var/db/com.kutamma.ghost.lid.active"
    public static let legacy = "/private/etc/sudoers.d/ghost"
    private static let developer = "anchor apple generic and certificate 1[field.1.2.840.113635.100.6.2.6] exists and certificate leaf[field.1.2.840.113635.100.6.1.13] exists and certificate leaf[subject.OU] = JFZAS6L24A"
    public static let client = "identifier \"com.kutamma.ghost\" and " + developer
    public static let server = "identifier \"\(label)\" and " + developer

    public static func matchesLegacy(_ data: Data, user: String) -> Bool {
        ["josseed", "MagdaIG"].contains { owner in
            let header = "# Ghost (github.com/\(owner)/ghost): Modo tapa cerrada sin contraseña. Lo quita uninstall.sh."
            let rule = "\(user) ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1"
            // AppleScript puede descomponer la ñ del comentario. La regla permanece idéntica.
            return [header, header.decomposedStringWithCanonicalMapping].contains { comment in
                data == Data("\(comment)\n\(rule)\n".utf8)
            }
        }
    }
}

@objc public protocol LidRPC {
    func migrateLegacy(reply: @escaping (Bool) -> Void)
    func request(_ enabled: Bool, reply: @escaping (Bool) -> Void)
}

// El servicio serializa todos los cambios. Una sesión ajena nunca se adopta.
public struct LidLease {
    public private(set) var owner: UUID?
    private var deadline: TimeInterval = 0
    public init() {}

    public mutating func renew(_ id: UUID, now: TimeInterval, acquire: () -> Bool) -> Bool {
        guard owner == id || (owner == nil && acquire()) else { return false }
        owner = id
        deadline = now + 30
        return true
    }

    public mutating func release(_ id: UUID, restore: () -> Bool) -> Bool {
        guard owner == id, restore() else { return false }
        owner = nil
        return true
    }

    public mutating func expire(now: TimeInterval, restore: () -> Bool) {
        if let id = owner, now >= deadline { _ = release(id, restore: restore) }
    }
}
