# TimetableSample

SwiftUIとThe Composable Architecture (TCA)を使用した時間割表示アプリケーションのサンプルプロジェクトです。

## 概要

TimetableSampleは、大学の時間割を視覚的に表示・管理するためのiOSアプリケーションです。カスタムの`Layout`プロトコルを実装することで、柔軟な時間割グリッドレイアウトを実現しています。

## 主な機能

- 📅 **時間割の視覚化**: 月曜日から金曜日までの授業を色分けして表示
- ➕ **授業の追加**: 空きコマをタップして新しい授業を追加
- ✏️ **授業の編集**: 既存の授業をタップして内容を編集
- 🔍 **空きコマの表示**: 授業が入っていない時間帯を自動的に表示
- ⚠️ **バリデーション**: 時間重複や範囲外エラーを自動チェック
- 🎨 **カラーカスタマイズ**: 8色から授業の色を選択可能
- 📱 **複数コマ対応**: 90分授業（2コマ連続）などに対応

## 技術スタック

- **SwiftUI**: UI構築
- **The Composable Architecture (TCA)**: 状態管理とアーキテクチャ
- **Swift Testing**: テストフレームワーク
- **Custom Layout**: SwiftUIの`Layout`プロトコルによるグリッドレイアウト

## 動作要件

- iOS 26.1以上
- Xcode 16.0以上
- Swift 6.0

## セットアップ

1. リポジトリをクローン:
```bash
git clone https://github.com/nanashiki/TimetableSample.git
cd TimetableSample
```

2. Xcodeでプロジェクトを開く:
```bash
open TimetableSample.xcodeproj
```

3. Swift Packageの依存関係が自動的に解決されます

4. シミュレーターまたは実機でビルド・実行

## ビルドとテスト

```bash
# ビルド
xcodebuild -project TimetableSample.xcodeproj -scheme TimetableSample -configuration Debug -destination 'generic/platform=iOS Simulator' -skipMacroValidation

# テスト実行
xcodebuild test -project TimetableSample.xcodeproj -scheme TimetableSample -destination 'platform=iOS Simulator,name=iPhone 16'
```

## アーキテクチャ

### レイヤー構成

```
├── Core/              # ドメインモデル層
├── Repositories/      # データ取得層
└── Views/            # プレゼンテーション層
    ├── Components/   # 再利用可能なUIコンポーネント
    └── Layouts/      # カスタムレイアウト実装
```

### The Composable Architecture (TCA)

このプロジェクトは、TCAのベストプラクティスに従って構築されています：

- **単方向データフロー**: 状態の変更を予測可能に
- **Reducer合成**: `Timetable`と`CourseForm`のReducerを組み合わせ
- **依存性注入**: `CourseRepository`をTCAのDependencyシステムで管理
- **テスタビリティ**: `TestStore`を使用した包括的なテスト

### カスタムレイアウト

SwiftUIの`Layout`プロトコルを実装した`TimetableLayout`により、時間割グリッドを実現：

- 曜日と時限に基づく動的な配置
- 複数コマにまたがる授業の自動レイアウト
- 親ビューのサイズに応じた柔軟なサイズ調整

## プロジェクト構造

詳細なプロジェクト構造については、[CLAUDE.md](./CLAUDE.md)を参照してください。

## テスト

プロジェクトには包括的なテストが含まれています：

- **TimetableTests**: メイン画面の動作テスト
- **CourseFormTests**: フォームのバリデーションとロジックテスト

すべてのテストはSwift Testingフレームワークを使用して記述されています。

## 依存関係

- [swift-composable-architecture](https://github.com/pointfreeco/swift-composable-architecture) (v1.23.1以上)

## ライセンス

このプロジェクトはサンプル・学習目的で作成されています。

## 作者

nanashiki

## 参考資料

- [The Composable Architecture](https://github.com/pointfreeco/swift-composable-architecture)
- [SwiftUI Layout Protocol](https://developer.apple.com/documentation/swiftui/layout)
- [Swift Testing](https://developer.apple.com/documentation/testing)
