import SwiftUI

struct CalendarPopoverView: View {
    @ObservedObject var viewModel: CalendarViewModel
    @ObservedObject var settings: AppSettings
    let onClose: () -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    private let headerBg = Color(red: 0.216, green: 0.235, blue: 0.259) // #373C42
    private let bodyBg = Color(red: 0.192, green: 0.212, blue: 0.235)   // #31363C

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                headerSection
                gridSection
                footerSection
            }
            .background(bodyBg)

            if viewModel.isShowingSettings {
                SettingsPanelView(settings: settings) {
                    withAnimation(.easeInOut(duration: 0.16)) {
                        viewModel.isShowingSettings = false
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
            }
        }
        .frame(width: 378, height: 362)
        .preferredColorScheme(.dark)
    }

    // MARK: - Top Month Switcher & Weekday Row

    private var headerSection: some View {
        VStack(spacing: 8) {
            HStack {
                NavIconButton(systemName: "chevron.left", helpText: "上个月") {
                    viewModel.previousMonth()
                }

                Spacer()

                Button {
                    viewModel.goToToday()
                } label: {
                    Text(viewModel.headerTitle)
                        .font(.system(size: 16.5, weight: .regular))
                        .tracking(0.4)
                        .foregroundColor(Color(red: 0.72, green: 0.75, blue: 0.79))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("点击回到今天")

                Spacer()

                NavIconButton(systemName: "chevron.right", helpText: "下个月") {
                    viewModel.nextMonth()
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 10)

            LazyVGrid(columns: columns, spacing: 0) {
                ForEach(CalendarService.weekdayHeaders, id: \.self) { title in
                    Text(title)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Color(red: 0.61, green: 0.64, blue: 0.68))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 10)
        }
        .background(headerBg)
    }

    // MARK: - 6x7 Date Grid

    private var gridSection: some View {
        LazyVGrid(columns: columns, spacing: 1) {
            ForEach(viewModel.days) { item in
                DayCellView(
                    item: item,
                    isSelected: viewModel.selectedDay.id == item.id,
                    showHolidayBadge: settings.showHolidayBadges
                ) {
                    viewModel.select(item)
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 4)
        .padding(.bottom, 2)
    }

    // MARK: - Bottom Bar

    private var footerSection: some View {
        HStack(spacing: 10) {
            FooterIconButton(systemName: "slider.horizontal.3", size: 14, helpText: "设置") {
                withAnimation(.easeInOut(duration: 0.16)) {
                    viewModel.isShowingSettings = true
                }
            }

            Button {
                viewModel.goToToday()
            } label: {
                Text(viewModel.selectedDay.footerSummaryText)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color(red: 0.59, green: 0.62, blue: 0.66))
                    .lineLimit(1)
            }
            .buttonStyle(.plain)
            .help("点击回到今天")

            if !viewModel.isViewingToday {
                Button {
                    viewModel.goToToday()
                } label: {
                    Text("今")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundColor(Color(red: 0.42, green: 0.68, blue: 0.88))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.white.opacity(0.08))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .help("回到今天")
            }

            Spacer()

            FooterIconButton(systemName: "xmark.circle", size: 15, helpText: "关闭日历面板") {
                onClose()
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 36)
    }
}

// MARK: - Single Date Cell

private struct DayCellView: View {
    let item: CalendarDayItem
    let isSelected: Bool
    let showHolidayBadge: Bool
    let onSelect: () -> Void

    @State private var isHovered = false

    private let todayRed = Color(red: 0.941, green: 0.298, blue: 0.239) // #F04C3D
    private let bodyBg = Color(red: 0.192, green: 0.212, blue: 0.235)

    var body: some View {
        Button(action: onSelect) {
            ZStack {
                // Circle highlight for Today / Selected / Hover
                if item.isToday {
                    Circle()
                        .fill(todayRed)
                        .frame(width: 40, height: 40)
                } else if isSelected {
                    Circle()
                        .fill(Color.white.opacity(0.10))
                        .overlay(
                            Circle()
                                .strokeBorder(Color.white.opacity(0.24), lineWidth: 1)
                        )
                        .frame(width: 40, height: 40)
                } else if isHovered {
                    Circle()
                        .fill(Color.white.opacity(0.06))
                        .frame(width: 40, height: 40)
                }

                // Solar day + Lunar/Festival subtitle
                VStack(spacing: 1) {
                    Text("\(item.day)")
                        .font(.system(size: 15.5, weight: .semibold))
                        .foregroundColor(dayNumberColor)

                    Text(item.subtitle)
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(subtitleColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: 42)
                }

                // Statutory holiday "休 / 班" corner badge
                if showHolidayBadge, let badge = item.holidayBadge {
                    Text(badge.text)
                        .font(.system(size: 8.5, weight: .semibold))
                        .foregroundColor(.white.opacity(item.isCurrentMonth || item.isToday ? 0.96 : 0.72))
                        .frame(width: 13, height: 13)
                        .background(
                            RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                                .fill(badgeColor(for: badge))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                                .strokeBorder(bodyBg, lineWidth: 1)
                        )
                        .offset(x: 15, y: -11)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 41)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }

    private var dayNumberColor: Color {
        if item.isToday {
            return Color(red: 0.99, green: 0.93, blue: 0.92)
        }
        if item.isCurrentMonth {
            return Color(red: 0.95, green: 0.96, blue: 0.98)
        }
        return Color(red: 0.46, green: 0.49, blue: 0.53)
    }

    private var subtitleColor: Color {
        if item.isToday {
            return Color(red: 0.98, green: 0.85, blue: 0.83)
        }
        if item.isSpecialSubtitle {
            return item.isCurrentMonth
                ? Color(red: 0.37, green: 0.58, blue: 0.73) // #5E94BA (节气/节日浅蓝)
                : Color(red: 0.31, green: 0.47, blue: 0.59)
        }
        return item.isCurrentMonth
            ? Color(red: 0.78, green: 0.81, blue: 0.84)
            : Color(red: 0.46, green: 0.49, blue: 0.53)
    }

    private func badgeColor(for badge: HolidayBadge) -> Color {
        let opacity: Double = (item.isCurrentMonth || item.isToday) ? 1.0 : 0.55
        switch badge {
        case .rest:
            return Color(red: 0.18, green: 0.61, blue: 0.37).opacity(opacity) // 休：青翠绿
        case .work:
            return Color(red: 0.72, green: 0.46, blue: 0.20).opacity(opacity) // 班：暖琥珀
        }
    }
}

// MARK: - Small Reusable Icon Buttons

private struct NavIconButton: View {
    let systemName: String
    let helpText: String
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 13.5, weight: .medium))
                .foregroundColor(
                    isHovered
                        ? Color.white.opacity(0.92)
                        : Color(red: 0.62, green: 0.65, blue: 0.69)
                )
                .frame(width: 26, height: 26)
                .background(
                    Circle()
                        .fill(isHovered ? Color.white.opacity(0.08) : Color.clear)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(helpText)
        .onHover { isHovered = $0 }
    }
}

private struct FooterIconButton: View {
    let systemName: String
    let size: CGFloat
    let helpText: String
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size, weight: .regular))
                .foregroundColor(
                    isHovered
                        ? Color.white.opacity(0.88)
                        : Color(red: 0.56, green: 0.59, blue: 0.63)
                )
                .frame(width: 24, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(helpText)
        .onHover { isHovered = $0 }
    }
}
