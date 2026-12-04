import AppKit
import Sparkle

/// Actualizaciones de Ghost con Sparkle 2.
///
/// El feed es `appcast.xml` del último release de GitHub (lo fija `scripts/build-release.sh`).
/// Cada actualización pasa tres comprobaciones antes de instalarse: la firma EdDSA del feed
/// (`SURequireSignedFeed`), la del DMG antes de extraerlo (`SUVerifyUpdateBeforeExtraction`) y la
/// firma de Apple de la app nueva, que debe ser del mismo Developer ID. Las compilaciones sin
/// clave pública (las de `install.sh`, forks) no tienen actualizador: «Buscar actualizaciones…»
/// abre la página de versiones.
@MainActor
final class GhostUpdates: NSObject, ObservableObject, SPUStandardUserDriverDelegate {
    static let releasesPage = URL(string: "https://github.com/josseed/ghost/releases/latest")!

    private var controller: SPUStandardUpdaterController?
    /// Una comprobación programada encontró una versión que la persona aún no ha visto (se avisa en el panel).
    @Published private(set) var pending: String?

    override init() {
        super.init()
        let info = Bundle.main.infoDictionary ?? [:]
        guard info["SUPublicEDKey"] is String, info["SUFeedURL"] is String else { return }
        controller = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: self)
    }

    var enabled: Bool { controller != nil }

    func check() {
        guard let controller else {
            NSWorkspace.shared.open(Self.releasesPage)
            return
        }
        // Ghost es una app de barra de menú y no está activa: trae al frente la ventana de Sparkle.
        NSApp.activate()
        controller.checkForUpdates(nil)
    }

    // MARK: - Avisos discretos (una app en segundo plano no roba el foco por una comprobación programada)

    nonisolated var supportsGentleScheduledUpdateReminders: Bool { true }

    nonisolated func standardUserDriverShouldHandleShowingScheduledUpdate(_: SUAppcastItem, andInImmediateFocus immediateFocus: Bool) -> Bool {
        immediateFocus
    }

    nonisolated func standardUserDriverWillHandleShowingUpdate(_ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState) {
        let version = update.displayVersionString
        Task { @MainActor in
            if handleShowingUpdate {
                NSApp.activate()
            } else {
                self.pending = version
            }
        }
    }

    nonisolated func standardUserDriverDidReceiveUserAttention(forUpdate _: SUAppcastItem) {
        Task { @MainActor in self.pending = nil }
    }

    nonisolated func standardUserDriverWillFinishUpdateSession() {
        Task { @MainActor in self.pending = nil }
    }
}
