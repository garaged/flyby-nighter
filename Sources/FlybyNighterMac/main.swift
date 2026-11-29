#if os(macOS)
import AppKit
import SpriteKit
import FlybyNighterCore
import FlybyNighterSpriteKit

@main
enum FlybyNighterMacMain {
    static func main() {
        let application = NSApplication.shared
        let delegate = FlybyNighterMacAppDelegate()
        application.delegate = delegate
        application.setActivationPolicy(.regular)
        application.activate(ignoringOtherApps: true)
        application.run()
        _ = delegate
    }
}

final class FlybyNighterMacAppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var window: NSWindow?
    private var gameView: MacKeyboardGameView?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let sceneSize = CGSize(width: 640, height: 600)
        let scene = FlybyNighterScene(size: sceneSize)

        let gameView = MacKeyboardGameView(frame: CGRect(origin: .zero, size: sceneSize))
        gameView.ignoresSiblingOrder = true
        gameView.preferredFramesPerSecond = 60
        gameView.gameScene = scene
        gameView.presentScene(scene)

        let window = NSWindow(
            contentRect: CGRect(origin: .zero, size: sceneSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Flyby Nighter"
        window.contentView = gameView
        window.delegate = self
        window.center()
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        window.makeFirstResponder(gameView)

        self.window = window
        self.gameView = gameView
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    func applicationWillResignActive(_ notification: Notification) { setPaused(true) }
    func applicationDidBecomeActive(_ notification: Notification) { setPaused(false) }
    func windowDidResignKey(_ notification: Notification) { setPaused(true) }
    func windowDidBecomeKey(_ notification: Notification) { setPaused(false) }

    private func setPaused(_ paused: Bool) {
        gameView?.resetInputState()
        gameView?.gameScene?.setLifecyclePaused(paused)
        gameView?.isPaused = paused
        if !paused { gameView?.requestKeyboardFocus() }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

#else
import Foundation

@main
enum UnsupportedPlatformApp {
    static func main() {
        print("FlybyNighterMac is only supported on macOS.")
    }
}
#endif
