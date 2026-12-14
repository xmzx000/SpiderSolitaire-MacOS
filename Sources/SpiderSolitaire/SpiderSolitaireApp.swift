import AppKit
import SwiftUI

@main
struct SpiderSolitaireApp: App {
    @NSApplicationDelegateAdaptor(WindowSizingDelegate.self) private var windowSizingDelegate

    var body: some Scene {
        WindowGroup("蜘蛛纸牌") {
            GameView()
                .frame(minWidth: 1040, minHeight: 720)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("新开一局…") {
                    NotificationCenter.default.post(name: .showNewGame, object: nil)
                }
                .keyboardShortcut("n")
            }
        }
    }
}

@MainActor
final class WindowSizingDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var terminationApproved = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let iconURL = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let icon = NSImage(contentsOf: iconURL) {
            NSApplication.shared.applicationIconImage = icon
        }

        DispatchQueue.main.async {
            guard let window = NSApplication.shared.windows.first else { return }
            window.setContentSize(NSSize(width: 1240, height: 820))
            window.center()
            window.delegate = self
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(quitGameNow),
            name: .quitGameNow,
            object: nil
        )
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard !terminationApproved else { return true }
        NotificationCenter.default.post(name: .requestQuitConfirmation, object: nil)
        return false
    }

    @objc private func quitGameNow(_ notification: Notification) {
        terminationApproved = true
        NSApplication.shared.terminate(nil)
    }
}

extension Notification.Name {
    static let showNewGame = Notification.Name("showNewGame")
    static let requestQuitConfirmation = Notification.Name("requestQuitConfirmation")
    static let quitGameNow = Notification.Name("quitGameNow")
}
