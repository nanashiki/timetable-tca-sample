//
//  CourseFormTests.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/21.
//

import ComposableArchitecture
import Foundation
import Testing

@testable import TimetableSample

struct CourseFormTests {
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
            id: UUID(2),
            title: "プログラミング基礎",
            room: "E201",
            teacher: "佐藤",
            day: .mon,
            startPeriod: 3,
            periodSpan: 2,
            color: .green
        ),
        TimetableCourse(
            id: UUID(3),
            title: "物理学",
            room: "W311",
            teacher: "鈴木",
            day: .wed,
            startPeriod: 2,
            periodSpan: 1,
            color: .orange
        ),
    ]

    struct Save {
        @Test("追加モードで授業が正しく保存されること")
        func saveNewCourse() async {
            let store = TestStore(
                initialState: CourseForm.State(
                    title: "電磁気学",
                    room: "W521",
                    teacher: "加藤",
                    day: .mon,
                    startPeriod: 2,
                    periodSpan: 1,
                    selectedColor: .purple,
                    existingCourses: mockCourses,
                    totalPeriods: 6
                )
            ) {
                CourseForm()
            } withDependencies: {
                $0.uuid = .constant(UUID(100))
            }

            await store.send(.saveTapped)
            await store.receive(\.delegate.saveCourse)
        }

        @Test("編集モードで授業が正しく更新されること")
        func updateExistingCourse() async {
            let editingCourseId = UUID(1)
            let store = TestStore(
                initialState: CourseForm.State(
                    title: "代数学",
                    room: "W622",
                    teacher: "山田",
                    day: .tue,
                    startPeriod: 2,
                    periodSpan: 2,
                    selectedColor: .red,
                    existingCourses: mockCourses,
                    totalPeriods: 6,
                    editingCourseId: editingCourseId
                )
            ) {
                CourseForm()
            }

            await store.send(.saveTapped)
            await store.receive(\.delegate.updateCourse)
        }
    }

    struct Validation {
        @Test("時限範囲を超える場合エラーが発生すること")
        func periodOutOfRange() {
            let errors = CourseForm.validateNewCourse(
                day: .mon,
                startPeriod: 5,
                periodSpan: 3,
                existingCourses: mockCourses,
                totalPeriods: 6
            )

            #expect(errors.contains(.periodOutOfRange(maxPeriod: 6)))
        }

        @Test("既存授業と時間が重複する場合エラーが発生すること（完全一致）")
        func conflictsWithCourse_exactMatch() {
            let errors = CourseForm.validateNewCourse(
                day: .mon,
                startPeriod: 1,
                periodSpan: 1,
                existingCourses: mockCourses,
                totalPeriods: 6
            )

            #expect(errors.contains(.conflictsWithCourse(title: "線形代数", periods: "1限")))
        }

        @Test("既存授業と時間が重複する場合エラーが発生すること（部分重複）")
        func conflictsWithCourse_partialOverlap() {
            let errors = CourseForm.validateNewCourse(
                day: .mon,
                startPeriod: 2,
                periodSpan: 2,  // 2-3限なので3限で重複
                existingCourses: mockCourses,
                totalPeriods: 6
            )

            #expect(errors.contains(.conflictsWithCourse(title: "プログラミング基礎", periods: "3〜4限")))
        }

        @Test("既存授業と時間が重複する場合エラーが発生すること（既存授業を包含）")
        func conflictsWithCourse_contains() {
            let errors = CourseForm.validateNewCourse(
                day: .mon,
                startPeriod: 1,
                periodSpan: 6,  // 1-6限なので3-4限を包含
                existingCourses: mockCourses,
                totalPeriods: 6
            )

            #expect(errors.contains(.conflictsWithCourse(title: "線形代数", periods: "1限")))
            #expect(errors.contains(.conflictsWithCourse(title: "プログラミング基礎", periods: "3〜4限")))
        }

        @Test("異なる曜日の場合は重複エラーが発生しないこと")
        func noConflict_differentDay() {
            let errors = CourseForm.validateNewCourse(
                day: .tue,
                startPeriod: 1,
                periodSpan: 1,
                existingCourses: mockCourses,
                totalPeriods: 6
            )

            #expect(errors.isEmpty)
        }

        @Test("同じ曜日でも時間が重複しない場合エラーが発生しないこと")
        func noConflict_sameDay_noOverlap() {
            let errors = CourseForm.validateNewCourse(
                day: .mon,
                startPeriod: 2,
                periodSpan: 1,
                existingCourses: mockCourses,
                totalPeriods: 6
            )

            #expect(errors.isEmpty)
        }

        @Test("編集モードで自分自身との重複はエラーにならないこと")
        func noConflict_editingSelf() {
            let editingId = UUID(1)
            let errors = CourseForm.validateNewCourse(
                day: .mon,
                startPeriod: 1,
                periodSpan: 1,
                existingCourses: mockCourses,
                totalPeriods: 6,
                editingCourseId: editingId
            )

            #expect(errors.isEmpty)
        }

        @Test("編集モードでも他の授業との重複はエラーになること")
        func conflict_editingOther() {
            let editingId = UUID(1)  // 線形代数を編集中
            let errors = CourseForm.validateNewCourse(
                day: .mon,
                startPeriod: 3,
                periodSpan: 1,  // プログラミング基礎と重複
                existingCourses: mockCourses,
                totalPeriods: 6,
                editingCourseId: editingId
            )

            #expect(errors.contains(.conflictsWithCourse(title: "プログラミング基礎", periods: "3〜4限")))
        }
    }

    struct ComputedProperties {
        @Test("タイトルが空でバリデーションエラーがない場合isValidがfalseであること")
        func isValid_emptyTitle() async {
            let store = TestStore(
                initialState: CourseForm.State(
                    title: "",
                    day: .mon,
                    startPeriod: 2,
                    existingCourses: mockCourses,
                    totalPeriods: 6
                )
            ) {
                CourseForm()
            }

            #expect(!store.state.isValid)
        }

        @Test("タイトルがあってもバリデーションエラーがある場合isValidがfalseであること")
        func isValid_withValidationError() async {
            let store = TestStore(
                initialState: CourseForm.State(
                    title: "数学",
                    day: .mon,
                    startPeriod: 1,  // 線形代数と重複
                    existingCourses: mockCourses,
                    totalPeriods: 6
                )
            ) {
                CourseForm()
            }

            #expect(!store.state.isValid)
            #expect(!store.state.validationErrors.isEmpty)
        }

        @Test("タイトルがありバリデーションエラーがない場合isValidがtrueであること")
        func isValid_valid() async {
            let store = TestStore(
                initialState: CourseForm.State(
                    title: "数学",
                    day: .mon,
                    startPeriod: 2,
                    existingCourses: mockCourses,
                    totalPeriods: 6
                )
            ) {
                CourseForm()
            }

            #expect(store.state.isValid)
            #expect(store.state.validationErrors.isEmpty)
        }

        @Test("editingCourseIdがnilの場合isEditModeがfalseであること")
        func isEditMode_false() async {
            let store = TestStore(
                initialState: CourseForm.State(
                    day: .mon,
                    startPeriod: 1,
                    existingCourses: mockCourses,
                    totalPeriods: 6,
                    editingCourseId: nil
                )
            ) {
                CourseForm()
            }

            #expect(!store.state.isEditMode)
        }

        @Test("editingCourseIdがある場合isEditModeがtrueであること")
        func isEditMode_true() async {
            let store = TestStore(
                initialState: CourseForm.State(
                    day: .mon,
                    startPeriod: 1,
                    existingCourses: mockCourses,
                    totalPeriods: 6,
                    editingCourseId: UUID(1)
                )
            ) {
                CourseForm()
            }

            #expect(store.state.isEditMode)
        }

        @Test("validationErrorsが正しく計算されること")
        func validationErrors() async {
            let store = TestStore(
                initialState: CourseForm.State(
                    day: .mon,
                    startPeriod: 1,
                    periodSpan: 1,
                    existingCourses: mockCourses,
                    totalPeriods: 6
                )
            ) {
                CourseForm()
            }

            #expect(store.state.validationErrors.count == 1)
            #expect(store.state.validationErrors.contains(.conflictsWithCourse(title: "線形代数", periods: "1限")))
        }
    }
}
