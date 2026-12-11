import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide Dock icon so MiniCalendar runs purely in the macOS top menu bar
        NSApp.setActivationPolicy(.accessory)
        statusBarController = StatusBarController()
    }
}

@main
enum MiniCalendarMain {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }
}
