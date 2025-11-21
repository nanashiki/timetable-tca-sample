//
//  EmptySlot.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/21.
//

import Foundation

struct EmptySlot: Identifiable, Equatable, Sendable {
    let id: UUID
    let day: Weekday
    let period: Int
}
