//
//  CourseForm.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/20.
//

import ComposableArchitecture
import SwiftUI

@Reducer
struct CourseForm {
    @ObservableState
    struct State: Equatable {
        var title: String = ""
        var room: String = ""
        var teacher: String = ""
        var day: Weekday
        var startPeriod: Int
        var periodSpan: Int = 1
        var selectedColor: CourseColor = .blue
        var existingCourses: [TimetableCourse] = []
        var totalPeriods: Int = 6
        var editingCourseId: UUID? = nil

        var validationErrors: [CourseValidationError] {
            validateNewCourse(
                day: day,
                startPeriod: startPeriod,
                periodSpan: periodSpan,
                existingCourses: existingCourses,
                totalPeriods: totalPeriods,
                editingCourseId: editingCourseId
            )
        }

        var isValid: Bool {
            !title.isEmpty && validationErrors.isEmpty
        }

        var isEditMode: Bool {
            editingCourseId != nil
        }
    }

    enum Action: BindableAction, Sendable {
        case binding(BindingAction<State>)
        case saveTapped
        case delegate(Delegate)

        @CasePathable
        enum Delegate: Sendable {
            case saveCourse(TimetableCourse)
            case updateCourse(id: UUID, course: TimetableCourse)
        }
    }

    var body: some Reducer<State, Action> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .saveTapped:
                if let editingId = state.editingCourseId {
                    // 編集モード: 既存のIDを保持
                    let course = TimetableCourse(
                        id: editingId,
                        title: state.title,
                        room: state.room,
                        teacher: state.teacher,
                        day: state.day,
                        startPeriod: state.startPeriod,
                        periodSpan: state.periodSpan,
                        color: state.selectedColor
                    )
                    return .send(.delegate(.updateCourse(id: editingId, course: course)))
                } else {
                    // 新規追加モード: 新しいIDを生成
                    let course = TimetableCourse(
                        id: UUID(),
                        title: state.title,
                        room: state.room,
                        teacher: state.teacher,
                        day: state.day,
                        startPeriod: state.startPeriod,
                        periodSpan: state.periodSpan,
                        color: state.selectedColor
                    )
                    return .send(.delegate(.saveCourse(course)))
                }

            case .binding, .delegate:
                return .none
            }
        }
    }

    /// 新しい授業のバリデーション
    static func validateNewCourse(
        day: Weekday,
        startPeriod: Int,
        periodSpan: Int,
        existingCourses: [TimetableCourse],
        totalPeriods: Int,
        editingCourseId: UUID? = nil  // 編集中のコースID（この場合は衝突チェックをスキップ）
    ) -> [CourseValidationError] {
        var errors: [CourseValidationError] = []

        // 範囲チェック: 時間割の範囲を超えないか
        if startPeriod + periodSpan > totalPeriods {
            errors.append(.periodOutOfRange(maxPeriod: totalPeriods))
        }

        // 衝突チェック: 同じ曜日の既存授業と重複しないか
        let conflictingCourses = existingCourses.filter { course in
            // 編集中のコース自身との衝突はチェックしない
            if let editingId = editingCourseId, course.id == editingId {
                return false
            }

            guard course.day == day else { return false }

            // 2つの時間範囲が重複するかチェック
            // A: startPeriod ..< startPeriod + periodSpan
            // B: course.startPeriod ..< course.startPeriod + course.periodSpan
            // 重複条件: A.start < B.end && B.start < A.end
            let aStart = startPeriod
            let aEnd = startPeriod + periodSpan
            let bStart = course.startPeriod
            let bEnd = course.startPeriod + course.periodSpan

            return aStart < bEnd && bStart < aEnd
        }

        for course in conflictingCourses {
            let periodsText =
                course.periodSpan == 1
                ? "\(course.startPeriod)限"
                : "\(course.startPeriod)〜\(course.startPeriod + course.periodSpan - 1)限"
            errors.append(.conflictsWithCourse(title: course.title, periods: periodsText))
        }

        return errors
    }
}

enum CourseValidationError: Equatable, Hashable, Sendable {
    case periodOutOfRange(maxPeriod: Int)
    case conflictsWithCourse(title: String, periods: String)

    var message: String {
        switch self {
        case .periodOutOfRange(let maxPeriod):
            return "授業が時間割の範囲を超えています（最大: \(maxPeriod)限）"
        case .conflictsWithCourse(let title, let periods):
            return "「\(title)」(\(periods)) と時間が重複しています"
        }
    }
}

struct CourseFormView: View {
    @Environment(\.dismiss) var dismiss
    @Bindable var store: StoreOf<CourseForm>

    var body: some View {
        NavigationStack {
            Form {
                Section("授業情報") {
                    TextField("授業名", text: $store.title)
                    TextField("教室", text: $store.room)
                    TextField("教員", text: $store.teacher)
                }

                Section("時間") {
                    Picker("曜日", selection: $store.day) {
                        ForEach(Weekday.allCases) { day in
                            Text(day.shortLabel).tag(day)
                        }
                    }

                    Picker("開始時限", selection: $store.startPeriod) {
                        ForEach(1...6, id: \.self) { period in
                            Text("\(period)限").tag(period)
                        }
                    }

                    Picker("コマ数", selection: $store.periodSpan) {
                        ForEach(1...4, id: \.self) { span in
                            Text("\(span)コマ").tag(span)
                        }
                    }
                }

                Section("色") {
                    Picker("色", selection: $store.selectedColor) {
                        ForEach(CourseColor.allCases) { colorOption in
                            HStack {
                                Circle()
                                    .fill(colorOption.color)
                                    .frame(width: 20, height: 20)
                                Text(colorOption.rawValue.capitalized)
                            }
                            .tag(colorOption)
                        }
                    }
                    .pickerStyle(.menu)
                }

                // バリデーションエラー表示
                if !store.validationErrors.isEmpty {
                    Section {
                        ForEach(store.validationErrors, id: \.self) { error in
                            Label {
                                Text(error.message)
                                    .foregroundStyle(Color.red)
                                    .font(.caption)
                            } icon: {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(Color.red)
                            }
                        }
                    }
                }
            }
            .navigationTitle(store.isEditMode ? "授業を編集" : "授業を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        store.send(.saveTapped)
                    }
                    .disabled(!store.isValid)
                }
            }
        }
    }
}

#Preview {
    CourseFormView(
        store: Store(initialState: CourseForm.State(day: .mon, startPeriod: 1)) {
            CourseForm()
        }
    )
}
