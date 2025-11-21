//
//  CourseRepository.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/21.
//

import ComposableArchitecture
import Foundation

protocol CourseRepository: Sendable {
    func fetchCourses() async throws -> [TimetableCourse]
}

struct CourseRepositoryImpl: CourseRepository {
    @concurrent
    func fetchCourses() async throws -> [TimetableCourse] {
        // 通信Mock
        try await Task.sleep(for: .seconds(1))
        let courses = [
            TimetableCourse(
                id: UUID(),
                title: "線形代数",
                room: "W621",
                teacher: "山田",
                day: .mon,
                startPeriod: 1,
                periodSpan: 1,
                color: .blue
            ),
            TimetableCourse(
                id: UUID(),
                title: "プログラミング基礎",
                room: "E201",
                teacher: "佐藤",
                day: .mon,
                startPeriod: 3,
                periodSpan: 2,
                color: .green
            ),
            TimetableCourse(
                id: UUID(),
                title: "物理学",
                room: "W311",
                teacher: "鈴木",
                day: .wed,
                startPeriod: 2,
                periodSpan: 1,
                color: .orange
            ),
            TimetableCourse(
                id: UUID(),
                title: "英語コミュニケーション",
                room: "L101",
                teacher: "田中",
                day: .fri,
                startPeriod: 5,
                periodSpan: 1,
                color: .purple
            ),
        ]

        return courses
    }
}

// MARK: - Dependency

nonisolated enum CourseRepositoryKey: DependencyKey {
    static let liveValue: any CourseRepository = CourseRepositoryImpl()

    #if DEBUG
    static let testValue: any CourseRepository = CourseRepositoryMock(mockCourse: [])
    #endif
}

extension DependencyValues {
    nonisolated var courseRepository: any CourseRepository {
        get { self[CourseRepositoryKey.self] }
        set { self[CourseRepositoryKey.self] = newValue }
    }
}

// MARK: - Mock

#if DEBUG

nonisolated struct CourseRepositoryMock: CourseRepository {
    var mockCourse: [TimetableCourse]
    var error: (any Error)?

    init(mockCourse: [TimetableCourse]) {
        self.mockCourse = mockCourse
        self.error = nil
    }

    init(error: any Error) {
        self.mockCourse = []
        self.error = error
    }

    func fetchCourses() async throws -> [TimetableCourse] {
        if let error {
            throw error
        }
        return mockCourse
    }
}

enum CourseRepositoryMockError: Error {
    case fetchFailed
}

#endif
