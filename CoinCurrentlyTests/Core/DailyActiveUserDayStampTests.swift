import Testing
@testable import CoinCurrently

@Suite("Daily active user day stamp")
struct DailyActiveUserDayStampTests {

    @Test("a UTC day change produces a new stamp")
    func dayStampChangesOnTheNextUTCDay() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let first = Date(timeIntervalSince1970: 1_700_000_000)
        let next = calendar.date(byAdding: .day, value: 1, to: first)!

        #expect(AnalyticsManager.dayStamp(first) != AnalyticsManager.dayStamp(next))
        #expect(AnalyticsManager.dayStamp(first) == AnalyticsManager.dayStamp(first.addingTimeInterval(60)))
    }
}
