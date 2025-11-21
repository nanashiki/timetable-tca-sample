//
//  TimetableCourse.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/20.
//

import Foundation

struct TimetableCourse: Identifiable, Equatable, Sendable {
    let id: UUID
    let title: String
    let room: String
    let teacher: String
    let day: Weekday
    let startPeriod: Int
    let periodSpan: Int
    let color: CourseColor
}
