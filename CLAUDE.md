# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## プロジェクト概要

TimetableSampleは、SwiftUIとThe Composable Architecture (TCA)を使用して構築された時間割表示アプリケーションのサンプルプロジェクトです。カスタムの`Layout`プロトコルを実装して、時間割グリッドを柔軟に表示します。

## ビルドとテスト

```bash
# Xcodeでビルド
xcodebuild -project TimetableSample.xcodeproj -scheme TimetableSample -configuration Debug -destination 'generic/platform=iOS Simulator' -skipMacroValidation

# テストを実行
xcodebuild test -project TimetableSample.xcodeproj -scheme TimetableSample -destination 'platform=iOS Simulator,name=iPhone 16'

# Xcodeでアプリを起動
open TimetableSample.xcodeproj
```

### テスト

プロジェクトはSwift Testingフレームワークを使用しています:

- **TimetableTests** (TimetableSampleTests/TimetableTests.swift)
  - 画面表示、授業の追加・編集、エラーハンドリングのテスト
  - `CourseRepositoryMock`を使用した依存性注入のテスト
  - TCAの`TestStore`を使用した状態変更の検証

- **CourseFormTests** (TimetableSampleTests/CourseFormTests.swift)
  - バリデーションロジックの包括的なテスト
  - 時間重複チェック、範囲チェックのテスト
  - 新規追加モードと編集モードの動作テスト

## アーキテクチャ

### The Composable Architecture (TCA)

このプロジェクトはThe Composable Architecture (v1.23.1以上)を使用しています:

- **Reducers**:
  - `Timetable`: メイン画面の状態管理（授業一覧、空き時限、ローディング状態）
  - `CourseForm`: 授業追加・編集フォームの状態管理（バリデーション含む）
- **State**: `Timetable.State`に`courses`、`emptySlots`、`isLoading`を格納
- **Store**: `TimetableSampleApp.swift`でグローバルストアを初期化し、`._printChanges()`で状態変更をデバッグ出力
- **Dependencies**: `@Dependency(\.courseRepository)`でリポジトリを注入
- **Delegation**: `CourseForm`から`Timetable`へのデータ受け渡しに`.delegate`アクションを使用

### カスタムレイアウトシステム

`TimetableLayout`(TimetableSample/Views/Layouts/TimetableLayout.swift)はSwiftUIの`Layout`プロトコルを実装し、時間割グリッドのレイアウトを実現しています:

- **グリッド計算**: `days`(曜日数)と`periods`(時限数)に基づいてセルの配置を計算
- **複数コマ対応**: `periodSpan`により授業が複数時限にまたがるレイアウトをサポート
- **動的サイズ**: `sizeThatFits`と`placeSubviews`で親ビューのサイズに応じた柔軟な配置
- **LayoutValueKey**: `TimetableLayoutInfoKey`を通じて各ビューに`dayIndex`、`startPeriod`、`periodSpan`の情報を付与

### コアコンポーネント

**Weekday** (TimetableSample/Core/Weekday.swift)
- 月〜金曜日を表現する`enum`
- `shortLabel`プロパティで日本語の曜日表示(月、火、水、木、金)

**TimetableCourse** (TimetableSample/Core/TimetableCourse.swift)
- 授業データモデル
- `day`、`startPeriod`、`periodSpan`でグリッド上の位置とサイズを定義
- `color`プロパティで視覚的な区別
- `Identifiable`、`Equatable`、`Sendable`に準拠

**CourseColor** (TimetableSample/Core/CourseColor.swift)
- 授業の色を表現する`enum`
- blue, green, orange, purple, red, pink, yellow, cyanの8色をサポート
- `color`プロパティでSwiftUIの`Color`に変換

**DayPeriodPair** (TimetableSample/Core/DayPeriodPair.swift)
- 曜日と時限のペアを表現する`struct`
- `Hashable`に準拠し、`Set`での使用に対応

**EmptySlot** (TimetableSample/Core/EmptySlot.swift)
- 空き時限を表現するデータモデル
- `day`と`period`で位置を特定
- `Identifiable`、`Equatable`、`Sendable`に準拠

### UIコンポーネント

**TimetableCourseCell** (TimetableSample/Views/Components/TimetableCourseCell.swift)
- 個別の授業セルのUIコンポーネント
- 授業名、教室、教員名を表示

**TimetableLoadingView** (TimetableSample/Views/Components/TimetableLoadingView.swift)
- 時間割読み込み中のローディング画面
- `ProgressView`とメッセージを表示

**CourseForm** (TimetableSample/Views/CourseForm.swift)
- 授業の追加・編集フォーム
- TCA Reducerとして実装
- バリデーション機能:
  - 時間割の範囲チェック（最大6限）
  - 既存授業との時間重複チェック
- 編集モードと新規追加モードをサポート

### Repository層

**CourseRepository** (TimetableSample/Repositories/CourseRepository.swift)
- 授業データの取得を担当するリポジトリパターン
- TCAの`DependencyKey`を使用した依存性注入
- `CourseRepositoryImpl`: 本番実装（1秒の通信Mockを含む）
- `CourseRepositoryMock`: テスト用モック実装

### レイアウトの使用方法

`.timetablePosition()`モディファイアを使用してビューを時間割グリッド上に配置:

```swift
TimetableCourseCell(course: course)
    .timetablePosition(
        day: course.day,
        startPeriod: course.startPeriod,
        periodSpan: course.periodSpan
    )
```

## プロジェクト設定

- **iOS Deployment Target**: iOS 26.1
- **Bundle Identifier**: app.nanashiki.TimetableSample
- **Swift Version**: 6.0
- **Swift Features**: Approachable Concurrency有効、MainActorをデフォルトActor Isolationに設定

## 依存関係

- **ComposableArchitecture**: swift-composable-architecture (1.23.1以上)
  - Package URL: https://github.com/pointfreeco/swift-composable-architecture

## コード構造

```
TimetableSample/
├── TimetableSampleApp.swift   # アプリのエントリポイントとグローバルストア
├── Core/                      # ドメインモデル
│   ├── Weekday.swift          # 曜日の定義
│   ├── TimetableCourse.swift  # 授業データモデル
│   ├── CourseColor.swift      # 授業の色定義
│   ├── DayPeriodPair.swift    # 曜日と時限のペア
│   └── EmptySlot.swift        # 空き時限モデル
├── Repositories/              # データ取得層
│   └── CourseRepository.swift # 授業データリポジトリとDependency設定
├── Views/
│   ├── Timetable.swift            # TCA Reducer、State、Action（時間割メイン画面）
│   ├── CourseForm.swift           # 授業追加・編集フォーム（TCA Reducer）
│   ├── Components/
│   │   ├── TimetableCourseCell.swift  # 授業セルUI
│   │   └── TimetableLoadingView.swift # ローディング画面
│   └── Layouts/
│       └── TimetableLayout.swift      # カスタムLayoutプロトコル実装
├── Assets.xcassets/
└── Tests/
    ├── TimetableTests.swift       # 時間割画面のテスト
    └── CourseFormTests.swift      # フォームのテスト
```
