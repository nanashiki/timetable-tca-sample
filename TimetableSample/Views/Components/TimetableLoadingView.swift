//
//  TimetableLoadingView.swift
//  TimetableSample
//
//  Created by nanashiki on 2025/11/21.
//

import SwiftUI

struct TimetableLoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("時間割を読み込み中...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
