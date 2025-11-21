//
//  Weekday.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/19.
//

enum Weekday: Int, CaseIterable, Identifiable, Sendable {
    case mon, tue, wed, thu, fri

    var id: Int { rawValue }

    var shortLabel: String {
        switch self {
        case .mon: return "月"
        case .tue: return "火"
        case .wed: return "水"
        case .thu: return "木"
        case .fri: return "金"
        }
    }
}
