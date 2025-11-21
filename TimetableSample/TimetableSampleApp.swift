//
//  TimetableSampleApp.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/19.
//

import ComposableArchitecture
import SwiftUI

@main
struct TimetableSampleApp: App {
    static let store = Store(initialState: Timetable.State()) {
        Timetable()
            #if DEBUG
        ._printChanges()
            #endif
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                TimetableView(store: TimetableSampleApp.store)
            }
        }
    }
}
