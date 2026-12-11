import Foundation
import ServiceManagement

enum MenuBarDisplayStyle: String, CaseIterable, Identifiable {
    case iconAndDateWeekday = "icon_date_weekday"
    case iconAndDate = "icon_date"
    case iconOnly = "icon_only"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .iconAndDateWeekday:
            return "图标 + 日期星期"
        case .iconAndDate:
            return "图标 + 日期"
        case .iconOnly:
            return "仅显示图标"
        }
    }
}

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private enum Keys {
        static let menuBarStyle = "menuBarDisplayStyle"
        static let showHolidayBadges = "showHolidayBadges"
    }

    @Published var menuBarStyle: MenuBarDisplayStyle {
        didSet {
            UserDefaults.standard.set(menuBarStyle.rawValue, forKey: Keys.menuBarStyle)
            NotificationCenter.default.post(name: .menuBarSettingsDidChange, object: nil)
        }
    }

    @Published var showHolidayBadges: Bool {
        didSet {
            UserDefaults.standard.set(showHolidayBadges, forKey: Keys.showHolidayBadges)
        }
    }

    @Published var launchAtLogin: Bool = false
    @Published var launchAtLoginError: String?

    private init() {
        let rawStyle = UserDefaults.standard.string(forKey: Keys.menuBarStyle) ?? ""
        self.menuBarStyle = MenuBarDisplayStyle(rawValue: rawStyle) ?? .iconAndDateWeekday

        if UserDefaults.standard.object(forKey: Keys.showHolidayBadges) == nil {
            self.showHolidayBadges = true
        } else {
            self.showHolidayBadges = UserDefaults.standard.bool(forKey: Keys.showHolidayBadges)
        }

        refreshLaunchAtLoginState()
    }

    func refreshLaunchAtLoginState() {
        guard isRunningInAppBundle else {
            launchAtLogin = false
            return
        }
        launchAtLogin = (SMAppService.mainApp.status == .enabled)
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        launchAtLoginError = nil
        guard isRunningInAppBundle else {
            launchAtLogin = false
            launchAtLoginError = "请先打包为 .app 应用后再开启开机自启"
            return
        }
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            refreshLaunchAtLoginState()
        } catch {
            refreshLaunchAtLoginState()
            launchAtLoginError = "设置开机自启失败：\(error.localizedDescription)"
        }
    }

    var isRunningInAppBundle: Bool {
        Bundle.main.bundleURL.pathExtension.lowercased() == "app"
    }
}

extension Notification.Name {
    static let menuBarSettingsDidChange = Notification.Name("MiniCalendar.menuBarSettingsDidChange")
}
