import SwiftUI
import AppKit

struct SettingsPanelView: View {
    @ObservedObject var settings: AppSettings
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Top bar
            HStack {
                Text("偏好设置")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 0.92, green: 0.94, blue: 0.96))

                Spacer()

                Button(action: onDismiss) {
                    Text("完成")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(red: 0.42, green: 0.68, blue: 0.88))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.08))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            Divider()
                .overlay(Color.white.opacity(0.08))

            // Menu bar style
            VStack(alignment: .leading, spacing: 8) {
                Text("顶部菜单栏显示")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(red: 0.65, green: 0.68, blue: 0.72))

                VStack(spacing: 6) {
                    ForEach(MenuBarDisplayStyle.allCases) { style in
                        Button {
                            settings.menuBarStyle = style
                        } label: {
                            HStack {
                                Image(systemName: settings.menuBarStyle == style ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 13))
                                    .foregroundColor(
                                        settings.menuBarStyle == style
                                            ? Color(red: 0.39, green: 0.64, blue: 0.82)
                                            : Color.white.opacity(0.35)
                                    )
                                Text(style.title)
                                    .font(.system(size: 12.5))
                                    .foregroundColor(Color(red: 0.88, green: 0.90, blue: 0.93))
                                Spacer()
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(settings.menuBarStyle == style ? Color.white.opacity(0.08) : Color.white.opacity(0.03))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Switches
            VStack(spacing: 12) {
                Toggle(isOn: $settings.showHolidayBadges) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("国内法定节假日“休 / 班”标记")
                            .font(.system(size: 12.5))
                            .foregroundColor(Color(red: 0.88, green: 0.90, blue: 0.93))
                        Text("在日期右上角显示国务院调休放假角标")
                            .font(.system(size: 10.5))
                            .foregroundColor(Color(red: 0.58, green: 0.61, blue: 0.65))
                    }
                }
                .toggleStyle(.switch)
                .controlSize(.small)

                Toggle(
                    isOn: Binding(
                        get: { settings.launchAtLogin },
                        set: { settings.setLaunchAtLogin($0) }
                    )
                ) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("开机自动启动")
                            .font(.system(size: 12.5))
                            .foregroundColor(Color(red: 0.88, green: 0.90, blue: 0.93))
                        if let err = settings.launchAtLoginError {
                            Text(err)
                                .font(.system(size: 10.5))
                                .foregroundColor(Color(red: 0.92, green: 0.45, blue: 0.40))
                        } else {
                            Text("登录 macOS 时自动在右上角菜单栏常驻")
                                .font(.system(size: 10.5))
                                .foregroundColor(Color(red: 0.58, green: 0.61, blue: 0.65))
                        }
                    }
                }
                .toggleStyle(.switch)
                .controlSize(.small)
            }

            Spacer(minLength: 4)

            Divider()
                .overlay(Color.white.opacity(0.08))

            HStack {
                Text("MiniCalendar")
                    .font(.system(size: 11))
                    .foregroundColor(Color.white.opacity(0.35))

                Spacer()

                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "power")
                            .font(.system(size: 11, weight: .medium))
                        Text("退出日历")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(Color(red: 0.94, green: 0.42, blue: 0.38))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color(red: 0.94, green: 0.32, blue: 0.28).opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.192, green: 0.212, blue: 0.235))
    }
}
