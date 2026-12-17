import Foundation

// macOS no publica una API de bloqueo para apps de barra de menú.
// Resolver en tiempo de ejecución y fallar de forma visible si deja de estar disponible.
enum SessionLock {
    static func lock() -> Bool {
        guard let library = dlopen("/System/Library/PrivateFrameworks/login.framework/login", RTLD_LAZY) else { return false }
        defer { dlclose(library) }
        guard let symbol = dlsym(library, "SACLockScreenImmediate") else { return false }
        typealias Lock = @convention(c) () -> Int32
        return unsafeBitCast(symbol, to: Lock.self)() == 0
    }
}
