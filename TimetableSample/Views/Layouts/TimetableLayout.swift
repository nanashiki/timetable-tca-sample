//
//  TimetableLayout.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/19.
//

import SwiftUI

struct TimetableLayout: Layout {
    let days: Int
    let periods: Int
    let columnSpacing: CGFloat
    let rowSpacing: CGFloat
    /// proposal.height が無いときの fallback 用
    let defaultRowHeight: CGFloat

    init(
        days: Int,
        periods: Int,
        columnSpacing: CGFloat = 4,
        rowSpacing: CGFloat = 4,
        rowHeight: CGFloat = 64
    ) {
        self.days = days
        self.periods = periods
        self.columnSpacing = columnSpacing
        self.rowSpacing = rowSpacing
        self.defaultRowHeight = rowHeight
    }

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let width = proposal.width ?? 320

        let height: CGFloat
        if let proposedHeight = proposal.height {
            // 親から高さが指定されているときはそれを使う
            height = proposedHeight
        } else {
            // 指定されていないときは従来通り
            let base = CGFloat(periods) * defaultRowHeight
            let spacing = CGFloat(max(0, periods - 1)) * rowSpacing
            height = base + spacing
        }

        return CGSize(width: width, height: height)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        // 列幅
        let totalColumnSpacing = CGFloat(max(0, days - 1)) * columnSpacing
        let columnWidth = (bounds.width - totalColumnSpacing) / CGFloat(days)

        // 行の高さを「与えられた高さ」で割って決める
        let totalRowSpacing = CGFloat(max(0, periods - 1)) * rowSpacing
        let effectiveRowHeight =
            (bounds.height - totalRowSpacing) / CGFloat(periods)

        for subview in subviews {
            let info = subview[TimetableLayoutInfoKey.self]

            let day = max(0, min(days - 1, info.dayIndex))
            // startPeriodは1-basedなので、配置計算時には0-basedに変換
            let start = max(0, min(periods - 1, info.startPeriod - 1))
            let span = max(1, min(periods - start, info.periodSpan))

            let x = bounds.minX + CGFloat(day) * (columnWidth + columnSpacing)

            let y = bounds.minY + CGFloat(start) * (effectiveRowHeight + rowSpacing)

            let height =
                CGFloat(span) * effectiveRowHeight + CGFloat(max(0, span - 1)) * rowSpacing

            let cellBounds = CGRect(
                x: x,
                y: y,
                width: columnWidth,
                height: height
            )

            subview.place(
                at: CGPoint(x: cellBounds.midX, y: cellBounds.midY),
                anchor: .center,
                proposal: ProposedViewSize(
                    width: cellBounds.width,
                    height: cellBounds.height
                )
            )
        }
    }
}

struct TimetableLayoutInfoKey: LayoutValueKey {
    static nonisolated let defaultValue = TimetableLayoutInfo(dayIndex: 0, startPeriod: 0, periodSpan: 1)
}

/// 各セルが「どの曜日の何限から何コマ分か」を持つための情報
struct TimetableLayoutInfo: Sendable {
    let dayIndex: Int  // 0 = 月
    let startPeriod: Int
    let periodSpan: Int
}

extension View {
    /// このビューを時間割のどこに置くか指定する
    func timetablePosition(
        dayIndex: Int,
        startPeriod: Int,
        periodSpan: Int = 1
    ) -> some View {
        layoutValue(
            key: TimetableLayoutInfoKey.self,
            value: TimetableLayoutInfo(
                dayIndex: dayIndex,
                startPeriod: startPeriod,
                periodSpan: periodSpan
            )
        )
    }

    /// Weekday 版の糖衣
    func timetablePosition(
        day: Weekday,
        startPeriod: Int,
        periodSpan: Int = 1
    ) -> some View {
        timetablePosition(
            dayIndex: day.rawValue,
            startPeriod: startPeriod,
            periodSpan: periodSpan
        )
    }
}
