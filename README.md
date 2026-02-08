# WatchAIChat - Apple Watch AI Chat App

Apple Watch上でAI（OpenAI / Anthropic）とリアルタイムにチャットできるwatchOSアプリです。

## Features

### watchOS App
- **AIチャット** - Apple Watch上で直接AIとテキスト会話
- **音声入力** - マイクボタンからディクテーション入力
- **クイック返信** - プリセットメッセージによるワンタップ送信
- **セッション管理** - 複数のチャット履歴を保持・切り替え
- **タイピングインジケーター** - AI応答待ちのアニメーション表示

### iOS Companion App
- **APIキー管理** - OpenAI / Anthropic のAPIキーを安全に設定
- **AIモデル選択** - GPT-4o, Claude Sonnet 等のモデル切り替え
- **システムプロンプト設定** - AIの振る舞いをカスタマイズ
- **クイック返信編集** - Watch側で使うプリセットメッセージを管理
- **チャット履歴閲覧** - Watch上での全会話をiPhoneで確認

### Shared
- **WatchConnectivity** - Watch ↔ iPhone 間のリアルタイムデータ同期
- **マルチプロバイダー対応** - OpenAI / Anthropic をプラグイン方式で切り替え

## Architecture

```
WatchAIChat/
├── Shared/                    # Watch・iOS共有コード
│   ├── Models/
│   │   ├── ChatMessage.swift      # メッセージモデル
│   │   ├── ChatSession.swift      # セッションモデル
│   │   └── AppSettings.swift      # 設定モデル
│   ├── Services/
│   │   ├── AIService.swift        # AI API通信
│   │   ├── PersistenceService.swift # データ永続化
│   │   └── ConnectivityService.swift # Watch-iPhone同期
│   └── Constants.swift
├── watchOS/                   # watchOS アプリ
│   ├── App/WatchApp.swift
│   ├── ViewModels/WatchChatViewModel.swift
│   └── Views/
│       ├── SessionListView.swift      # セッション一覧
│       ├── ChatView.swift             # チャット画面
│       ├── MessageBubble.swift        # メッセージ吹き出し
│       ├── QuickRepliesView.swift     # クイック返信
│       └── DictationInputView.swift   # 音声/テキスト入力
├── iOS/                       # iOS Companion アプリ
│   ├── App/WatchAIChatApp.swift
│   ├── ViewModels/
│   │   ├── SettingsViewModel.swift
│   │   └── ChatHistoryViewModel.swift
│   └── Views/
│       ├── SettingsView.swift         # 設定画面
│       ├── ChatHistoryView.swift      # チャット履歴一覧
│       └── ChatDetailView.swift       # チャット詳細
└── project.yml                # XcodeGen プロジェクト定義
```

## Requirements

- Xcode 15.0+
- iOS 17.0+
- watchOS 10.0+
- Swift 5.9+
- OpenAI or Anthropic API key

## Setup

### 1. Clone the repository

```bash
git clone <repo-url>
cd WatchAIChat
```

### 2. Generate Xcode project (using XcodeGen)

```bash
brew install xcodegen
xcodegen generate
```

### 3. Open in Xcode

```bash
open WatchAIChat.xcodeproj
```

### 4. Configure App Group

1. Xcode > Signing & Capabilities で App Group を追加
2. `group.com.watchaichat.shared` を設定（iOS / watchOS 両ターゲット）

### 5. Build & Run

1. iOS ターゲットを選択し、iPhoneシミュレータで実行
2. watchOS ターゲットを選択し、Watchシミュレータで実行

### 6. Set API Key

1. iPhone アプリの Settings タブを開く
2. AI Provider を選択（OpenAI or Anthropic）
3. API Key を入力
4. 「Save & Sync to Watch」をタップ

## Tech Stack

| Layer | Technology |
|-------|-----------|
| UI | SwiftUI |
| Architecture | MVVM |
| Persistence | UserDefaults (App Group) |
| Networking | URLSession + async/await |
| Watch-Phone Sync | WatchConnectivity |
| AI API | OpenAI Chat Completions / Anthropic Messages |

## License

MIT
