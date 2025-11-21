//
//  ContentView.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/19.
//

import ComposableArchitecture
import SwiftUI

@Reducer
struct Timetable {
    @Dependency(\.courseRepository) var courseRepository
    @Dependency(\.uuid) var uuid

    @ObservableState
    struct State: Equatable {
        var courses: [TimetableCourse] = []
        var emptySlots: [EmptySlot] = []
        var isLoading: Bool = false
        var isErrorPresented: Bool = false
        var errorMessage: String?
        @Presents var courseForm: CourseForm.State?
    }

    enum Action: BindableAction, Sendable {
        case appear
        case coursesLoaded([TimetableCourse])
        case coursesLoadFailed(String)

        case showAddCourseSheet(day: Weekday, period: Int)
        case showEditCourseSheet(course: TimetableCourse)
        case courseForm(PresentationAction<CourseForm.Action>)

        case binding(BindingAction<State>)
    }

    var body: some Reducer<State, Action> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .appear:
                state.isLoading = true
                state.errorMessage = nil
                return .run { send in
                    let courses = try await courseRepository.fetchCourses()
                    await send(.coursesLoaded(courses))
                } catch: { error, send in
                    await send(.coursesLoadFailed(error.localizedDescription))
                }

            case .coursesLoaded(let courses):
                state.isLoading = false
                state.courses = courses
                state.emptySlots = calculateEmptySlots(
                    from: state.courses,
                    days: Weekday.allCases,
                    totalPeriods: 6
                )
                return .none

            case .coursesLoadFailed(let errorMessage):
                state.isLoading = false
                state.isErrorPresented = true
                state.errorMessage = errorMessage
                return .none
            case .showAddCourseSheet(let day, let period):
                state.courseForm = CourseForm.State(
                    day: day,
                    startPeriod: period,
                    existingCourses: state.courses,
                    totalPeriods: 6
                )
                return .none

            case .showEditCourseSheet(let course):
                state.courseForm = CourseForm.State(
                    title: course.title,
                    room: course.room,
                    teacher: course.teacher,
                    day: course.day,
                    startPeriod: course.startPeriod,
                    periodSpan: course.periodSpan,
                    selectedColor: course.color,
                    existingCourses: state.courses,
                    totalPeriods: 6,
                    editingCourseId: course.id
                )
                return .none

            case .courseForm(.presented(.delegate(.saveCourse(let course)))):
                state.courses.append(course)
                // 授業追加後に空きコマを再計算
                state.emptySlots = calculateEmptySlots(
                    from: state.courses,
                    days: Weekday.allCases,
                    totalPeriods: 6
                )
                state.courseForm = nil
                return .none

            case .courseForm(.presented(.delegate(.updateCourse(let id, let course)))):
                // 既存のコースを新しいコースで置き換え
                if let index = state.courses.firstIndex(where: { $0.id == id }) {
                    state.courses[index] = course
                    // 授業更新後に空きコマを再計算
                    state.emptySlots = calculateEmptySlots(
                        from: state.courses,
                        days: Weekday.allCases,
                        totalPeriods: 6
                    )
                }
                state.courseForm = nil
                return .none

            case .courseForm:
                return .none
            case .binding(_):
                return .none
            }
        }
        .ifLet(\.$courseForm, action: \.courseForm) {
            CourseForm()
        }
    }

    /// 授業リストから空きコマを計算する
    func calculateEmptySlots(
        from courses: [TimetableCourse],
        days: [Weekday],
        totalPeriods: Int
    ) -> [EmptySlot] {
        // 全てのセルを生成
        var allSlots: Set<DayPeriodPair> = []
        for day in days {
            for period in 1...totalPeriods {
                allSlots.insert(DayPeriodPair(day: day, period: period))
            }
        }

        // 授業で埋まっているセルを除外
        for course in courses {
            for offset in 0..<course.periodSpan {
                let period = course.startPeriod + offset
                if period < totalPeriods {
                    allSlots.remove(DayPeriodPair(day: course.day, period: period))
                }
            }
        }

        // 残ったセルをEmptySlotに変換してソート
        return
            allSlots
            .map { EmptySlot(id: uuid(), day: $0.day, period: $0.period) }
            .sorted { lhs, rhs in
                if lhs.day.rawValue != rhs.day.rawValue {
                    return lhs.day.rawValue < rhs.day.rawValue
                }
                return lhs.period < rhs.period
            }
    }
}
struct TimetableView: View {
    @Bindable var store: StoreOf<Timetable>
    private let periods = 6
    private let rowHeight: CGFloat = 64

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                // 曜日ヘッダー
                HStack(spacing: 0) {
                    Text("")
                        .frame(width: 40)

                    ForEach(Weekday.allCases) { day in
                        Text(day.shortLabel)
                            .font(.caption)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 4)

                // ヘッダーを除いた残りの高さを計算
                let contentHeight = max(proxy.size.height - 4.0, 0.0)

                HStack(spacing: 0) {
                    // 左側の「1,2,3,...限」列
                    VStack(spacing: 0) {
                        ForEach(0..<periods, id: \.self) { i in
                            Text("\(i + 1)")
                                .font(.caption)
                                .frame(width: 40, height: contentHeight / CGFloat(periods), alignment: .top)
                        }
                    }

                    if store.isLoading {
                        TimetableLoadingView()
                    } else {
                        TimetableLayout(
                            days: Weekday.allCases.count,
                            periods: periods,
                            columnSpacing: 4,
                            rowSpacing: 4,
                            rowHeight: contentHeight / CGFloat(periods)  // fallback 用
                        ) {
                            // 空のコマ
                            ForEach(store.emptySlots) { slot in
                                Button {
                                    store.send(.showAddCourseSheet(day: slot.day, period: slot.period))
                                } label: {
                                    RoundedRectangle(cornerRadius: 6)
                                        .foregroundStyle(Color.gray.opacity(0.2))
                                }
                                .timetablePosition(
                                    day: slot.day,
                                    startPeriod: slot.period,
                                    periodSpan: 1
                                )
                            }

                            // 授業コマ
                            ForEach(store.courses) { course in
                                Button {
                                    store.send(.showEditCourseSheet(course: course))
                                } label: {
                                    TimetableCourseCell(course: course)
                                }
                                .buttonStyle(.plain)
                                .timetablePosition(
                                    day: course.day,
                                    startPeriod: course.startPeriod,
                                    periodSpan: course.periodSpan
                                )
                            }
                        }
                    }
                }
                .frame(height: contentHeight)
                .padding(.horizontal, 8)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .onAppear {
            store.send(.appear)
        }
        .navigationTitle(Text("時間割"))
        .sheet(item: $store.scope(state: \.courseForm, action: \.courseForm)) { store in
            CourseFormView(store: store)
        }
        .alert("エラー", isPresented: $store.isErrorPresented, presenting: store.errorMessage) { _ in
            Button("OK", role: .cancel) {}
        } message: { errorMessage in
            Text(errorMessage)
        }
    }
}

#Preview {
    NavigationStack {
        TimetableView(
            store: Store(initialState: Timetable.State()) {
                Timetable()
            }
        )
    }
}
