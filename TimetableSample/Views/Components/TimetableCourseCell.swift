//
//  TimetableCourseCell.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/19.
//

import SwiftUI

struct TimetableCourseCell: View {
    let course: TimetableCourse

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(course.title)
                .font(.caption)
                .fontWeight(.bold)
                .lineLimit(3)

            Spacer()

            Text(course.room)
                .font(.caption2)

            Text(course.teacher)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(6)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(course.color.color.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

#Preview {
    TimetableCourseCell(
        course: TimetableCourse(
            id: UUID(),
            title: "Sample Course",
            room: "101",
            teacher: "John Doe",
            day: .mon,
            startPeriod: 1,
            periodSpan: 2,
            color: .blue
        )
    )
}
