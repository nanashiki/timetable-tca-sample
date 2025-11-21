//
//  CourseColor.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/20.
//

import Foundation
import SwiftUI

enum CourseColor: String, CaseIterable, Identifiable, Sendable {
    case blue, green, orange, purple, red, pink, yellow, cyan

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .blue: return .blue
        case .green: return .green
        case .orange: return .orange
        case .purple: return .purple
        case .red: return .red
        case .pink: return .pink
        case .yellow: return .yellow
        case .cyan: return .cyan
        }
    }
}
