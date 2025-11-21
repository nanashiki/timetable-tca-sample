//
//  DayPeriodPair.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/21.
//

/// 曜日と時限のペア（Setで使用するためHashable）
struct DayPeriodPair: Hashable {
    let day: Weekday
    let period: Int
}
