//
//  AnalyticsManager.swift
//  CoinCurrently
//
//  Created by Oscar Berggren on 2026-05-04.
//

import Foundation
#if os(iOS)
import Aptabase
#endif

enum AptabaseConfigurator {
    nonisolated(unsafe) private static var isConfigured = false

    static func configureIfNeeded() {
#if os(iOS)
        guard !isRunningTests, !isConfigured else { return }
        guard let appKey = AppSecrets.aptabaseAppKey else { return }
        isConfigured = true
        Aptabase.shared.initialize(appKey: appKey)
        AnalyticsManager.shared.trackDailyActiveUserIfNeeded()
#endif
    }
}

final class AnalyticsManager: @unchecked Sendable {
    static let shared = AnalyticsManager()

    /// Aptabase counts a daily active user from any event sent that UTC day.
    private static let eventName = "daily_active"
    private static let lastTrackedDayKey = "analytics.dailyActiveDay"

    private init() {}

    func trackDailyActiveUserIfNeeded(now: Date = Date(), defaults: UserDefaults = .standard) {
#if os(iOS)
        guard !isRunningTests, AppSecrets.aptabaseAppKey != nil else { return }
        let day = Self.dayStamp(now)
        guard defaults.string(forKey: Self.lastTrackedDayKey) != day else { return }
        defaults.set(day, forKey: Self.lastTrackedDayKey)
        let properties: [String: Any] = [:]
        Aptabase.shared.trackEvent(Self.eventName, with: properties)
#endif
    }

    static func dayStamp(_ date: Date) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}
