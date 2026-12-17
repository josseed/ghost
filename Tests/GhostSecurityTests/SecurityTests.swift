import Foundation
import Security
#if canImport(XCTest)
import XCTest
import GhostSecurity
typealias TestBase = XCTestCase
#else
// Permite ejecutar las mismas pruebas con las Command Line Tools, sin Xcode.
class TestBase {}
#endif

final class SecurityTests: TestBase {
    func testRejectAmbiguousRequests() {
        for path in ["unknown", "user@quit", "off:123", "off/other", "off?x=1", "on?minutes=nan",
                     "on?minutes=1&hours=2", "on?hours=inf", "on?minutes=0", "on?minutes=43201",
                     "on?minutes=1.1", "on?minutes=-1", "on?hours=1e308", "login-on#fragment"] {
            equal(ExternalAction.parse(URL(string: "ghost://" + path)!), .reject, path)
        }
        equal(ExternalAction.parse(URL(string: "https://quit")!), .reject)
    }

    func testMutationsRequireConsent() {
        for path in ["on?hours=1.5", "on?minutes=43200", "start", "off", "toggle", "sleep", "curtain",
                     "wake", "toggle-ghost", "sleepwalker-on", "sonambulo-off", "toggle-lid", "lid-on",
                     "lid-off", "login-on", "login-off", "quit", "prepare-uninstall"] {
            guard case .confirm = ExternalAction.parse(URL(string: "ghost://" + path)!) else {
                fatalError(path)
            }
        }
        equal(ExternalAction.parse(URL(string: "ghost://settings")!), .view)
    }

    func testRequirementsCompileAndRejectTestProcess() throws {
        var code: SecCode?
        equal(SecCodeCopySelf([], &code), errSecSuccess)
        for text in [LidIdentity.client, LidIdentity.server] {
            var req: SecRequirement?
            equal(SecRequirementCreateWithString(text as CFString, [], &req), errSecSuccess)
            guard let code, let req else { fatalError() }
            deny(SecCodeCheckValidity(code, [], req) == errSecSuccess)
        }
    }

    func testMigrationOnlyAcceptsOriginalRule() {
        let data = Data(("# Ghost (github.com/josseed/ghost): Modo tapa cerrada sin contraseña. Lo quita uninstall.sh.\n" +
                         "user ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1\n").utf8)
        check(LidIdentity.matchesLegacy(data, user: "user"))
        let decomposed = Data(String(decoding: data, as: UTF8.self).decomposedStringWithCanonicalMapping.utf8)
        equal(decomposed.count, data.count + 1)
        check(LidIdentity.matchesLegacy(decomposed, user: "user"))
        deny(LidIdentity.matchesLegacy(data, user: "other"))
        deny(LidIdentity.matchesLegacy(data + Data("# custom".utf8), user: "user"))
    }

    func testRecoveryAndRetry() {
        var lease = LidLease()
        let id = UUID()
        deny(lease.renew(id, now: 0) { false })
        check(lease.renew(id, now: 0) { true })
        deny(lease.renew(UUID(), now: 1) { fatalError() })
        check(lease.renew(id, now: 5) { fatalError() })
        lease.expire(now: 32) { fatalError() }
        lease.expire(now: 35) { false }
        equal(lease.owner, id)
        lease.expire(now: 40) { true }
        check(lease.owner == nil)
    }

    func testDisconnectRestoresOnlyOwnSession() {
        var lease = LidLease()
        let id = UUID()
        check(lease.renew(id, now: 0) { true })
        deny(lease.release(UUID()) { fatalError() })
        check(lease.release(id) { true })
        check(lease.owner == nil)
    }

    func testPrivateStatusReplacesLink() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let file = dir.appendingPathComponent("status")
        let target = dir.appendingPathComponent("other")
        try PrivateStatus.write("initial", to: target)
        try FileManager.default.createSymbolicLink(at: file, withDestinationURL: target)
        try PrivateStatus.write("updated", to: file)
        equal(try String(contentsOf: target, encoding: .utf8), "initial")
        equal(try String(contentsOf: file, encoding: .utf8), "updated")
        for (url, expected) in [(dir, 0o700), (file, 0o600)] {
            let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
            equal(attrs[.posixPermissions] as? Int, expected)
        }
    }
}


private func check(_ value: Bool, file: StaticString = #file, line: UInt = #line) {
    #if canImport(XCTest)
    XCTAssertTrue(value, file: file, line: line)
    #else
    precondition(value, file: file, line: line)
    #endif
}

private func deny(_ value: Bool, file: StaticString = #file, line: UInt = #line) {
    check(!value, file: file, line: line)
}

private func equal<T: Equatable>(_ a: T, _ b: T, _ message: String = "", file: StaticString = #file, line: UInt = #line) {
    #if canImport(XCTest)
    XCTAssertEqual(a, b, message, file: file, line: line)
    #else
    precondition(a == b, message, file: file, line: line)
    #endif
}

#if !canImport(XCTest)
@main
enum Runner {
    static func main() throws {
        let suite = SecurityTests()
        suite.testRejectAmbiguousRequests()
        suite.testMutationsRequireConsent()
        try suite.testRequirementsCompileAndRejectTestProcess()
        suite.testMigrationOnlyAcceptsOriginalRule()
        suite.testRecoveryAndRetry()
        suite.testDisconnectRestoresOnlyOwnSession()
        try suite.testPrivateStatusReplacesLink()
        print("7 pruebas de seguridad superadas")
    }
}
#endif
