import Foundation
import LunarSwift

enum CalendarService {
    static let weekdayHeaders = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]

    private static var mondayFirstCalendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = Locale(identifier: "zh_CN")
        cal.timeZone = .current
        cal.firstWeekday = 2 // Monday
        cal.minimumDaysInFirstWeek = 7
        return cal
    }()

    private static let majorSolarFestivals: [String: String] = [
        "1-1": "元旦",
        "5-1": "劳动节",
        "10-1": "国庆节"
    ]

    private static let commonSolarFestivals: [String: String] = [
        "2-14": "情人节",
        "3-8": "妇女节",
        "3-12": "植树节",
        "3-15": "消费者日",
        "4-1": "愚人节",
        "5-4": "青年节",
        "6-1": "儿童节",
        "7-1": "建党节",
        "8-1": "建军节",
        "9-10": "教师节",
        "10-31": "万圣夜",
        "11-11": "光棍节",
        "12-1": "艾滋病日",
        "12-13": "公祭日",
        "12-24": "平安夜",
        "12-25": "圣诞节"
    ]

    private static let secondaryLunarFestivals: [String: String] = [
        "3-3": "上巳节",
        "7-15": "中元节",
        "10-1": "寒衣节",
        "10-15": "下元节",
        "12-23": "小年"
    ]

    /// Generates 42 days (6 rows x 7 columns, Monday-first) for the given year & month.
    static func generateMonthGrid(year: Int, month: Int, today: Date = Date()) -> [CalendarDayItem] {
        var cal = mondayFirstCalendar
        cal.timeZone = .current

        guard let firstOfMonth = cal.date(from: DateComponents(year: year, month: month, day: 1, hour: 12)) else {
            return []
        }

        // Apple Calendar weekday: 1 = Sunday, 2 = Monday, ..., 7 = Saturday
        let appleWeekday = cal.component(.weekday, from: firstOfMonth)
        // Offset from Monday (0 for Monday ... 6 for Sunday)
        let leadingDays = (appleWeekday + 5) % 7

        guard let gridStart = cal.date(byAdding: .day, value: -leadingDays, to: firstOfMonth) else {
            return []
        }

        let todayComps = cal.dateComponents([.year, .month, .day], from: today)

        return (0..<42).compactMap { offset in
            guard let cellDate = cal.date(byAdding: .day, value: offset, to: gridStart) else {
                return nil
            }
            return buildDayItem(for: cellDate, displayedMonth: month, displayedYear: year, todayComponents: todayComps, calendar: cal)
        }
    }

    static func buildDayItem(for date: Date, displayedMonth: Int? = nil, displayedYear: Int? = nil, today: Date = Date()) -> CalendarDayItem {
        var cal = mondayFirstCalendar
        cal.timeZone = .current
        let comps = cal.dateComponents([.year, .month, .day], from: date)
        let todayComps = cal.dateComponents([.year, .month, .day], from: today)
        return buildDayItem(
            for: date,
            displayedMonth: displayedMonth ?? (comps.month ?? 1),
            displayedYear: displayedYear ?? (comps.year ?? 2026),
            todayComponents: todayComps,
            calendar: cal
        )
    }

    static func menuBarTitle(for date: Date, style: MenuBarDisplayStyle) -> String {
        switch style {
        case .iconOnly:
            return ""
        case .iconAndDate:
            let solar = Solar.fromDate(date: date)
            return "\(solar.month)月\(solar.day)日"
        case .iconAndDateWeekday:
            let solar = Solar.fromDate(date: date)
            return "\(solar.month)月\(solar.day)日 周\(solar.weekInChinese)"
        }
    }

    private static func buildDayItem(
        for date: Date,
        displayedMonth: Int,
        displayedYear: Int,
        todayComponents: DateComponents,
        calendar: Calendar
    ) -> CalendarDayItem {
        let comps = calendar.dateComponents([.year, .month, .day, .weekday], from: date)
        let y = comps.year ?? 2026
        let m = comps.month ?? 1
        let d = comps.day ?? 1
        let weekday = comps.weekday ?? 2 // 1 = Sun, 7 = Sat

        let solar = Solar.fromYmdHms(year: y, month: m, day: d)
        let lunar = solar.lunar

        let isCurrentMonth = (y == displayedYear && m == displayedMonth)
        let isToday = (y == todayComponents.year && m == todayComponents.month && d == todayComponents.day)
        let isWeekend = (weekday == 1 || weekday == 7)

        let (subtitle, isSpecial) = resolveSubtitle(solar: solar, lunar: lunar, appleWeekday: weekday)

        let lunarMonthDay = "\(lunar.monthInChinese)月\(lunar.dayInChinese)"
        let lunarYear = "\(lunar.yearInGanZhi)\(lunar.yearShengXiao)年"
        let weekOfYear = max(1, calendar.component(.weekOfYear, from: date))
        let weekdayText = "周\(solar.weekInChinese)"

        var badge: HolidayBadge? = nil
        var holidayName: String? = nil
        if let holiday = HolidayUtil.getHolidayByYmd(year: y, month: m, day: d) {
            badge = holiday.work ? .work : .rest
            holidayName = holiday.name
        }

        let id = String(format: "%04d-%02d-%02d", y, m, d)

        return CalendarDayItem(
            id: id,
            date: date,
            year: y,
            month: m,
            day: d,
            isCurrentMonth: isCurrentMonth,
            isToday: isToday,
            isWeekend: isWeekend,
            subtitle: subtitle,
            isSpecialSubtitle: isSpecial,
            lunarMonthDayText: lunarMonthDay,
            lunarYearText: lunarYear,
            weekOfYear: weekOfYear,
            weekdayText: weekdayText,
            holidayBadge: badge,
            holidayName: holidayName
        )
    }

    private static func resolveSubtitle(solar: Solar, lunar: Lunar, appleWeekday: Int) -> (String, Bool) {
        // 1. Major Lunar Festivals (春节、除夕、元宵节、端午节、七夕节、中秋节、重阳节、腊八节、龙头节)
        if let primaryLunar = lunar.festivals.first, !primaryLunar.isEmpty {
            return (primaryLunar, true)
        }

        // 2. Major Statutory Solar Festivals (元旦、劳动节、国庆节)
        let solarKey = "\(solar.month)-\(solar.day)"
        if let majorSolar = majorSolarFestivals[solarKey] {
            return (majorSolar, true)
        }

        // 3. 24 Solar Terms (二十四节气：立春..立冬、小雪、冬至等)
        let jieQi = lunar.jieQi
        if !jieQi.isEmpty {
            return (jieQi, true)
        }

        // 4. Traditional Secondary Lunar Festivals (寒衣节、下元节、中元节、小年、上巳节 - 仅非闰月触发)
        if lunar.month > 0 {
            let lunarKey = "\(lunar.month)-\(lunar.day)"
            if let secondaryLunar = secondaryLunarFestivals[lunarKey] {
                return (secondaryLunar, true)
            }
        }

        // 5. Common Relative Weekday Festivals (母亲节、父亲节、感恩节)
        if let relativeFestival = resolveRelativeWeekdayFestival(month: solar.month, day: solar.day, appleWeekday: appleWeekday) {
            return (relativeFestival, true)
        }

        // 6. Common Solar Festivals (情人节、妇女节、儿童节、光棍节、圣诞节等)
        if let commonSolar = commonSolarFestivals[solarKey] {
            return (commonSolar, true)
        }

        // 7. First day of Lunar Month shows Lunar Month name (如：正月、十月、冬月、腊月、闰六月)
        if lunar.day == 1 {
            return ("\(lunar.monthInChinese)月", false)
        }

        // 8. Standard Lunar Day (初二 .. 三十)
        return (lunar.dayInChinese, false)
    }

    private static func resolveRelativeWeekdayFestival(month: Int, day: Int, appleWeekday: Int) -> String? {
        let occurrenceIndex = (day - 1) / 7 + 1 // 1st, 2nd, 3rd, 4th...
        // Mother's Day: 2nd Sunday of May (Sunday = 1)
        if month == 5 && appleWeekday == 1 && occurrenceIndex == 2 {
            return "母亲节"
        }
        // Father's Day: 3rd Sunday of June (Sunday = 1)
        if month == 6 && appleWeekday == 1 && occurrenceIndex == 3 {
            return "父亲节"
        }
        // Thanksgiving: 4th Thursday of November (Thursday = 5)
        if month == 11 && appleWeekday == 5 && occurrenceIndex == 4 {
            return "感恩节"
        }
        return nil
    }
}
