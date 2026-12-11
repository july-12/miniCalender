import Foundation
import Combine

final class CalendarViewModel: ObservableObject {
    @Published private(set) var displayedYear: Int
    @Published private(set) var displayedMonth: Int
    @Published private(set) var days: [CalendarDayItem] = []
    @Published var selectedDay: CalendarDayItem
    @Published var isShowingSettings: Bool = false

    private var todayAnchorId: String = ""

    init(now: Date = Date()) {
        let cal = Calendar.current
        let y = cal.component(.year, from: now)
        let m = cal.component(.month, from: now)
        self.displayedYear = y
        self.displayedMonth = m
        let todayItem = CalendarService.buildDayItem(for: now, displayedMonth: m, displayedYear: y, today: now)
        self.selectedDay = todayItem
        self.todayAnchorId = todayItem.id
        reloadGrid(now: now)
    }

    var headerTitle: String {
        String(format: "%04d / %02d", displayedYear, displayedMonth)
    }

    var isViewingToday: Bool {
        let now = Date()
        let cal = Calendar.current
        let y = cal.component(.year, from: now)
        let m = cal.component(.month, from: now)
        return displayedYear == y && displayedMonth == m && selectedDay.isToday
    }

    func previousMonth() {
        if displayedMonth == 1 {
            displayedYear -= 1
            displayedMonth = 12
        } else {
            displayedMonth -= 1
        }
        reloadGrid()
    }

    func nextMonth() {
        if displayedMonth == 12 {
            displayedYear += 1
            displayedMonth = 1
        } else {
            displayedMonth += 1
        }
        reloadGrid()
    }

    func goToToday() {
        let now = Date()
        let cal = Calendar.current
        displayedYear = cal.component(.year, from: now)
        displayedMonth = cal.component(.month, from: now)
        let todayItem = CalendarService.buildDayItem(for: now, displayedMonth: displayedMonth, displayedYear: displayedYear, today: now)
        selectedDay = todayItem
        todayAnchorId = todayItem.id
        reloadGrid(now: now)
    }

    func select(_ item: CalendarDayItem) {
        selectedDay = item
    }

    /// Called when popover opens or system day changes so "Today" never goes stale overnight.
    func refreshIfDayChanged() {
        let now = Date()
        let currentToday = CalendarService.buildDayItem(for: now, displayedMonth: displayedMonth, displayedYear: displayedYear, today: now)
        if currentToday.id != todayAnchorId {
            goToToday()
        } else {
            reloadGrid(now: now)
        }
    }

    private func reloadGrid(now: Date = Date()) {
        let generated = CalendarService.generateMonthGrid(year: displayedYear, month: displayedMonth, today: now)
        days = generated
        if let updatedSelected = generated.first(where: { $0.id == selectedDay.id }) {
            selectedDay = updatedSelected
        } else {
            selectedDay = CalendarService.buildDayItem(
                for: selectedDay.date,
                displayedMonth: displayedMonth,
                displayedYear: displayedYear,
                today: now
            )
        }
    }
}
