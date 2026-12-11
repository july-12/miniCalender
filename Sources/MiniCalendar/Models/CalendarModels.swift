import Foundation

enum HolidayBadge: Equatable {
    case rest   // 休
    case work   // 班

    var text: String {
        switch self {
        case .rest: return "休"
        case .work: return "班"
        }
    }
}

struct CalendarDayItem: Identifiable, Equatable {
    let id: String
    let date: Date
    let year: Int
    let month: Int
    let day: Int
    let isCurrentMonth: Bool
    let isToday: Bool
    let isWeekend: Bool
    let subtitle: String
    let isSpecialSubtitle: Bool
    let lunarMonthDayText: String
    let lunarYearText: String
    let weekOfYear: Int
    let weekdayText: String
    let holidayBadge: HolidayBadge?
    let holidayName: String?

    var footerSummaryText: String {
        "\(month)月\(day)日 第\(weekOfYear)周 \(lunarMonthDayText)"
    }
}
