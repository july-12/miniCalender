import XCTest
@testable import MiniCalendar

final class CalendarServiceTests: XCTestCase {
    func testNovember2026GridMatchesScreenshot() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = .current
        let oct28 = cal.date(from: DateComponents(year: 2026, month: 10, day: 28, hour: 12))!

        let grid = CalendarService.generateMonthGrid(year: 2026, month: 11, today: oct28)
        XCTAssertEqual(grid.count, 42)

        // First cell of 2026-11 grid (Monday-first) is 2026-10-26 (十七)
        XCTAssertEqual(grid.first?.id, "2026-10-26")
        XCTAssertEqual(grid.first?.subtitle, "十七")
        XCTAssertFalse(grid.first!.isCurrentMonth)

        // Last cell of 2026-11 grid is 2026-12-06 (廿八)
        XCTAssertEqual(grid.last?.id, "2026-12-06")
        XCTAssertEqual(grid.last?.subtitle, "廿八")

        // Today marker on 2026-10-28 + footer text "10月28日 第43周 九月十九"
        let todayCell = grid.first { $0.id == "2026-10-28" }
        XCTAssertNotNil(todayCell)
        XCTAssertTrue(todayCell!.isToday)
        XCTAssertEqual(todayCell?.footerSummaryText, "10月28日 第43周 九月十九")

        // Solar terms & festivals in 2026-11
        XCTAssertEqual(grid.first { $0.id == "2026-11-07" }?.subtitle, "立冬")
        XCTAssertEqual(grid.first { $0.id == "2026-11-09" }?.subtitle, "寒衣节")
        XCTAssertEqual(grid.first { $0.id == "2026-11-11" }?.subtitle, "光棍节")
        XCTAssertEqual(grid.first { $0.id == "2026-11-22" }?.subtitle, "小雪")
        XCTAssertEqual(grid.first { $0.id == "2026-11-23" }?.subtitle, "下元节")
        XCTAssertEqual(grid.first { $0.id == "2026-11-26" }?.subtitle, "感恩节")
    }

    func testStatutoryHolidayBadges2026() {
        let octGrid = CalendarService.generateMonthGrid(year: 2026, month: 10)
        // 2026-10-01 National Day -> 休
        let oct1 = octGrid.first { $0.id == "2026-10-01" }
        XCTAssertEqual(oct1?.holidayBadge, .rest)

        // 2026-10-10 Makeup workday -> 班
        let oct10 = octGrid.first { $0.id == "2026-10-10" }
        XCTAssertEqual(oct10?.holidayBadge, .work)
    }
}
