import AppKit
import SwiftUI

final class StatusBarController: NSObject, NSPopoverDelegate {
    private let statusItem: NSStatusItem
    private let popover: NSPopover
    private let viewModel = CalendarViewModel()
    private let settings = AppSettings.shared

    private var eventMonitor: Any?
    private var refreshTimer: Timer?

    override init() {
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        self.popover = NSPopover()
        super.init()

        configurePopover()
        configureStatusBarButton()
        observeSystemEvents()
        updateStatusBarAppearance()
    }

    deinit {
        stopEventMonitor()
        refreshTimer?.invalidate()
    }

    private func configurePopover() {
        popover.contentSize = NSSize(width: 378, height: 362)
        popover.behavior = .transient
        popover.animates = true
        popover.appearance = NSAppearance(named: .darkAqua)
        popover.delegate = self

        let rootView = CalendarPopoverView(
            viewModel: viewModel,
            settings: settings,
            onClose: { [weak self] in
                self?.closePopover()
            }
        )
        let hostingController = NSHostingController(rootView: rootView)
        popover.contentViewController = hostingController
    }

    private func configureStatusBarButton() {
        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(handleStatusBarClick(_:))
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        button.font = NSFont.monospacedDigitSystemFont(ofSize: 12.5, weight: .regular)
    }

    func updateStatusBarAppearance() {
        guard let button = statusItem.button else { return }

        let config = NSImage.SymbolConfiguration(pointSize: 13.5, weight: .regular)
        let image = NSImage(systemSymbolName: "calendar", accessibilityDescription: "MiniCalendar")?
            .withSymbolConfiguration(config)
        image?.isTemplate = true
        button.image = image

        let title = CalendarService.menuBarTitle(for: Date(), style: settings.menuBarStyle)
        if title.isEmpty {
            button.title = ""
            button.imagePosition = .imageOnly
        } else {
            button.title = " " + title
            button.imagePosition = .imageLeading
        }
    }

    @objc private func handleStatusBarClick(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else {
            togglePopover(sender)
            return
        }

        if event.type == .rightMouseUp || (event.type == .leftMouseUp && event.modifierFlags.contains(.control)) {
            showContextMenu()
        } else {
            togglePopover(sender)
        }
    }

    func togglePopover(_ sender: AnyObject?) {
        if popover.isShown {
            closePopover()
        } else {
            showPopover()
        }
    }

    func showPopover() {
        guard let button = statusItem.button else { return }
        viewModel.refreshIfDayChanged()
        updateStatusBarAppearance()

        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
        startEventMonitor()
    }

    func closePopover() {
        if popover.isShown {
            popover.performClose(nil)
        }
        stopEventMonitor()
    }

    func popoverDidClose(_ notification: Notification) {
        stopEventMonitor()
        viewModel.isShowingSettings = false
    }

    private func showContextMenu() {
        closePopover()
        let menu = NSMenu()

        let openItem = NSMenuItem(title: "打开日历", action: #selector(openFromMenu), keyEquivalent: "")
        openItem.target = self
        menu.addItem(openItem)

        let todayItem = NSMenuItem(title: "回到今天", action: #selector(jumpToTodayFromMenu), keyEquivalent: "t")
        todayItem.target = self
        menu.addItem(todayItem)

        let settingsItem = NSMenuItem(title: "偏好设置...", action: #selector(openSettingsFromMenu), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "退出 MiniCalendar", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @objc private func openFromMenu() {
        DispatchQueue.main.async { [weak self] in
            self?.showPopover()
        }
    }

    @objc private func jumpToTodayFromMenu() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.viewModel.goToToday()
            self.showPopover()
        }
    }

    @objc private func openSettingsFromMenu() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.viewModel.isShowingSettings = true
            self.showPopover()
        }
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    // MARK: - Event Monitoring & Day Change Refresh

    private func startEventMonitor() {
        guard eventMonitor == nil else { return }
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            guard let self, self.popover.isShown else { return }
            self.closePopover()
        }
    }

    private func stopEventMonitor() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }

    private func observeSystemEvents() {
        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(handleSystemDateOrSettingsChange), name: .NSCalendarDayChanged, object: nil)
        nc.addObserver(self, selector: #selector(handleSystemDateOrSettingsChange), name: .NSSystemClockDidChange, object: nil)
        nc.addObserver(self, selector: #selector(handleSystemDateOrSettingsChange), name: .menuBarSettingsDidChange, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(handleSystemDateOrSettingsChange),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )

        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.updateStatusBarAppearance()
        }
    }

    @objc private func handleSystemDateOrSettingsChange() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.updateStatusBarAppearance()
            self.viewModel.refreshIfDayChanged()
        }
    }
}
