//
//  TimetableTests.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/21.
//

import ComposableArchitecture
import Foundation
import Testing

@testable import TimetableSample

struct TimetableTests {
    static let mockCourses = [
        TimetableCourse(
            id: UUID(1),
            title: "線形代数",
            room: "W621",
            teacher: "山田",
            day: .mon,
            startPeriod: 1,
            periodSpan: 1,
            color: .blue
        ),
        TimetableCourse(
            id: UUID(1),
            title: "プログラミング基礎",
            room: "E201",
            teacher: "佐藤",
            day: .mon,
            startPeriod: 3,
            periodSpan: 2,
            color: .green
        ),
        TimetableCourse(
            id: UUID(2),
            title: "物理学",
            room: "W311",
            teacher: "鈴木",
            day: .wed,
            startPeriod: 2,
            periodSpan: 1,
            color: .orange
        ),
        TimetableCourse(
            id: UUID(3),
            title: "英語コミュニケーション",
            room: "L101",
            teacher: "田中",
            day: .fri,
            startPeriod: 5,
            periodSpan: 1,
            color: .purple
        ),
    ]
    static let mockEmptySlot: [EmptySlot] = [
        EmptySlot(id: UUID(0), day: .mon, period: 2),
        EmptySlot(id: UUID(0), day: .mon, period: 5),
        EmptySlot(id: UUID(0), day: .mon, period: 6),
        EmptySlot(id: UUID(0), day: .tue, period: 1),
        EmptySlot(id: UUID(0), day: .tue, period: 2),
        EmptySlot(id: UUID(0), day: .tue, period: 3),
        EmptySlot(id: UUID(0), day: .tue, period: 4),
        EmptySlot(id: UUID(0), day: .tue, period: 5),
        EmptySlot(id: UUID(0), day: .tue, period: 6),
        EmptySlot(id: UUID(0), day: .wed, period: 1),
        EmptySlot(id: UUID(0), day: .wed, period: 3),
        EmptySlot(id: UUID(0), day: .wed, period: 4),
        EmptySlot(id: UUID(0), day: .wed, period: 5),
        EmptySlot(id: UUID(0), day: .wed, period: 6),
        EmptySlot(id: UUID(0), day: .thu, period: 1),
        EmptySlot(id: UUID(0), day: .thu, period: 2),
        EmptySlot(id: UUID(0), day: .thu, period: 3),
        EmptySlot(id: UUID(0), day: .thu, period: 4),
        EmptySlot(id: UUID(0), day: .thu, period: 5),
        EmptySlot(id: UUID(0), day: .thu, period: 6),
        EmptySlot(id: UUID(0), day: .fri, period: 1),
        EmptySlot(id: UUID(0), day: .fri, period: 2),
        EmptySlot(id: UUID(0), day: .fri, period: 3),
        EmptySlot(id: UUID(0), day: .fri, period: 4),
        EmptySlot(id: UUID(0), day: .fri, period: 6),
    ]

    struct Appear {
        @Test("初回表示が正しく行われること")
        func appear() async {

            let store = TestStore(initialState: Timetable.State()) {
                Timetable()
            } withDependencies: {
                $0.uuid = .constant(UUID(0))
                $0.courseRepository = CourseRepositoryMock(mockCourse: mockCourses)
            }

            await store.send(.appear) {
                $0.isLoading = true
                $0.errorMessage = nil
            }

            await store.receive(\.coursesLoaded) {
                $0.isLoading = false
                $0.courses = mockCourses
                $0.emptySlots = mockEmptySlot
            }
        }

        @Test("初回表示でエラーが発生した場合正しくエラーが出ること")
        func appear_error() async {
            let store = TestStore(initialState: Timetable.State()) {
                Timetable()
            } withDependencies: {
                $0.courseRepository = CourseRepositoryMock(error: CourseRepositoryMockError.fetchFailed)
            }

            await store.send(.appear) {
                $0.isLoading = true
                $0.errorMessage = nil
            }

            await store.receive(\.coursesLoadFailed) {
                $0.isLoading = false
                $0.isErrorPresented = true
                $0.errorMessage = "The operation couldn’t be completed. (TimetableSample.CourseRepositoryMockError error 0.)"
            }
        }
    }

    struct ShowAddCourseSheet {
        @Test
        func addCourse() async {
            let store = TestStore(
                initialState: Timetable.State(
                    courses: mockCourses,
                    emptySlots: mockEmptySlot
                )
            ) {
                Timetable()
            } withDependencies: { _ in
            }

            await store.send(.showAddCourseSheet(day: .mon, period: 2)) {
                $0.courseForm = CourseForm.State(
                    day: .mon,
                    startPeriod: 2,
                    existingCourses: mockCourses,
                    totalPeriods: 6
                )
            }
        }
    }

    struct ShowEditCourseSheet {
        @Test
        func showEditCourseSheet() async {
            let store = TestStore(
                initialState: Timetable.State(
                    courses: mockCourses,
                    emptySlots: mockEmptySlot
                )
            ) {
                Timetable()
            } withDependencies: { _ in
            }

            await store.send(.showEditCourseSheet(course: mockCourses[0])) {
                $0.courseForm = CourseForm.State(
                    title: "線形代数",
                    room: "W621",
                    teacher: "山田",
                    day: .mon,
                    startPeriod: 1,
                    existingCourses: mockCourses,
                    totalPeriods: 6,
                    editingCourseId: mockCourses[0].id
                )
            }
        }
    }

    struct _CourseForm {
        @Test("授業が正しく追加されること")
        func courseForm_add() async {
            let store = TestStore(
                initialState: Timetable.State(
                    courses: mockCourses,
                    emptySlots: mockEmptySlot,
                    courseForm: CourseForm.State(
                        day: .mon,
                        startPeriod: 2,
                        existingCourses: mockCourses,
                        totalPeriods: 6
                    )
                )
            ) {
                Timetable()
            } withDependencies: {
                $0.uuid = .constant(UUID(0))
            }

            let newCourse = TimetableCourse(
                id: UUID(0),
                title: "電磁気学",
                room: "W521",
                teacher: "加藤",
                day: .mon,
                startPeriod: 2,
                periodSpan: 1,
                color: .blue
            )

            await store.send(.courseForm(.presented(.delegate(.saveCourse(newCourse))))) {
                $0.courseForm = nil
                $0.courses.append(newCourse)
                $0.emptySlots = [
                    EmptySlot(id: UUID(0), day: .mon, period: 5),
                    EmptySlot(id: UUID(0), day: .mon, period: 6),
                    EmptySlot(id: UUID(0), day: .tue, period: 1),
                    EmptySlot(id: UUID(0), day: .tue, period: 2),
                    EmptySlot(id: UUID(0), day: .tue, period: 3),
                    EmptySlot(id: UUID(0), day: .tue, period: 4),
                    EmptySlot(id: UUID(0), day: .tue, period: 5),
                    EmptySlot(id: UUID(0), day: .tue, period: 6),
                    EmptySlot(id: UUID(0), day: .wed, period: 1),
                    EmptySlot(id: UUID(0), day: .wed, period: 3),
                    EmptySlot(id: UUID(0), day: .wed, period: 4),
                    EmptySlot(id: UUID(0), day: .wed, period: 5),
                    EmptySlot(id: UUID(0), day: .wed, period: 6),
                    EmptySlot(id: UUID(0), day: .thu, period: 1),
                    EmptySlot(id: UUID(0), day: .thu, period: 2),
                    EmptySlot(id: UUID(0), day: .thu, period: 3),
                    EmptySlot(id: UUID(0), day: .thu, period: 4),
                    EmptySlot(id: UUID(0), day: .thu, period: 5),
                    EmptySlot(id: UUID(0), day: .thu, period: 6),
                    EmptySlot(id: UUID(0), day: .fri, period: 1),
                    EmptySlot(id: UUID(0), day: .fri, period: 2),
                    EmptySlot(id: UUID(0), day: .fri, period: 3),
                    EmptySlot(id: UUID(0), day: .fri, period: 4),
                    EmptySlot(id: UUID(0), day: .fri, period: 6),
                ]
            }
        }

        @Test("授業が正しく編集されること")
        func courseForm_edit() async {
            let store = TestStore(
                initialState: Timetable.State(
                    courses: mockCourses,
                    emptySlots: mockEmptySlot,
                    courseForm: CourseForm.State(
                        title: "線形代数",
                        room: "W621",
                        teacher: "山田",
                        day: .mon,
                        startPeriod: 1,
                        existingCourses: mockCourses,
                        totalPeriods: 6,
                        editingCourseId: mockCourses[0].id
                    )
                )
            ) {
                Timetable()
            } withDependencies: {
                $0.uuid = .constant(UUID(0))
            }

            let newCourse = TimetableCourse(
                id: UUID(1),
                title: "電磁気学",
                room: "W521",
                teacher: "加藤",
                day: .mon,
                startPeriod: 1,
                periodSpan: 2,
                color: .blue
            )

            await store.send(.courseForm(.presented(.delegate(.updateCourse(id: UUID(1), course: newCourse))))) {
                $0.courseForm = nil
                $0.courses.remove(at: 0)
                $0.courses.insert(newCourse, at: 0)
                $0.emptySlots = [
                    EmptySlot(id: UUID(0), day: .mon, period: 5),
                    EmptySlot(id: UUID(0), day: .mon, period: 6),
                    EmptySlot(id: UUID(0), day: .tue, period: 1),
                    EmptySlot(id: UUID(0), day: .tue, period: 2),
                    EmptySlot(id: UUID(0), day: .tue, period: 3),
                    EmptySlot(id: UUID(0), day: .tue, period: 4),
                    EmptySlot(id: UUID(0), day: .tue, period: 5),
                    EmptySlot(id: UUID(0), day: .tue, period: 6),
                    EmptySlot(id: UUID(0), day: .wed, period: 1),
                    EmptySlot(id: UUID(0), day: .wed, period: 3),
                    EmptySlot(id: UUID(0), day: .wed, period: 4),
                    EmptySlot(id: UUID(0), day: .wed, period: 5),
                    EmptySlot(id: UUID(0), day: .wed, period: 6),
                    EmptySlot(id: UUID(0), day: .thu, period: 1),
                    EmptySlot(id: UUID(0), day: .thu, period: 2),
                    EmptySlot(id: UUID(0), day: .thu, period: 3),
                    EmptySlot(id: UUID(0), day: .thu, period: 4),
                    EmptySlot(id: UUID(0), day: .thu, period: 5),
                    EmptySlot(id: UUID(0), day: .thu, period: 6),
                    EmptySlot(id: UUID(0), day: .fri, period: 1),
                    EmptySlot(id: UUID(0), day: .fri, period: 2),
                    EmptySlot(id: UUID(0), day: .fri, period: 3),
                    EmptySlot(id: UUID(0), day: .fri, period: 4),
                    EmptySlot(id: UUID(0), day: .fri, period: 6),
                ]
            }
        }
    }
}
