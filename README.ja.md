<div align="center">

<img src="docs/assets/banner.svg" alt="Hi Skydive" width="100%">

**Mac で「Hi Skydive」と話しかけるだけで、Siri を使わずに Skydive の音声入力を開始。**

<p>
  <a href="https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg"><img src="https://img.shields.io/badge/macOS%20%E7%89%88%E3%82%92%E3%83%80%E3%82%A6%E3%83%B3%E3%83%AD%E3%83%BC%E3%83%89-v1.0.0%20DMG-1266BC?style=for-the-badge&amp;logo=apple&amp;logoColor=white&amp;labelColor=101722" alt="macOS 版をダウンロード · v1.0.0 DMG"></a>
</p>

<p><a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <b>日本語</b> · <a href="README.ko.md">한국어</a> · <a href="README.pt.md">Português</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a></p>

<p><a href="#install">インストール</a> · <a href="#first-use">使い方</a> · <a href="docs/setup.md">トラブル対処</a> · <a href="docs/testing.md">テスト</a> · <a href="LICENSE">MIT ライセンス</a></p>

</div>

Hi Skydive は [Mac 版 ChatGPT の Skydive](https://openai.com/index/meet-skydive/) と連携する、独立開発のメニューバーアプリです。Mac 上で合言葉を認識すると、マイクを解放してから Skydive の音声入力を開始します。

## 主な機能

- **ローカル認識**　macOS の米国英語の音声入力モデルを使い、録音や文字起こしを保存しません。
- **音声モードを直接起動**　前回の入力方法に左右されるショートカットよりも **Session → Start Voice** を優先します。
- **会話を維持**　既存の音声セッションが終了するまで待ち、ミュートを勝手に解除しません。
- **メニューバーと Dock**　状態の確認、一時停止、再開、終了ができます。ログイン時の起動は任意です。

<a id="install"></a>

## インストール

**Hi Skydive は macOS 専用です。Windows には対応していません。**

**[DMG をダウンロード](https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg)** · [v1.0.0](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0) · Apple Silicon + Intel

ディスクイメージを開き、**Hi Skydive** を「アプリケーション」にドラッグして、そこから起動します。Universal 2 版は Developer ID で署名済みで、Apple の公証を受けています。Xcode や開発者アカウントは不要です。

macOS 26 以降、インストール済みの **en_US** 音声入力モデル、[Mac 版 ChatGPT の Skydive](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac) が必要です。Skydive を一度開き、バックグラウンドで起動しておきます。

[リリースノートとチェックサム](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0)

### ソースからビルド

Swift 6.2 以降と macOS 26 以降の SDK が必要です。

```sh
git clone https://github.com/occcat/hi-skydive.git
cd hi-skydive
./build --local
open "Hi Skydive.app"
```

プロジェクト内にローカル署名済みアプリが作成されます。開発者アカウント、API キー、`.env` は不要です。

<a id="first-use"></a>

## 最初の使い方

ソースからビルドした場合は、メニューバーの **使用引导…** を開き、**麦克风**（マイク）と **辅助功能**（アクセシビリティ）を許可します。**试试口令** で Mac 上で練習するか、**开始使用** で設定を完了します。権限の確認は **权限设置** から行えます。ダウンロード版 v1.0.0 では、以下の手順 1、2 で権限を設定してください。

1. メニューバーのマイクをクリックします。画面表示は簡体字中国語です。**允许辅助功能…** を選び、システム設定の「プライバシーとセキュリティ」で Hi Skydive にアクセシビリティを許可します。
2. 同じメニューから **允许麦克风…** を選んでマイクを許可します。
3. マイクが塗りつぶされたら **Hi Skydive** とだけ言い、**Talk or type** が表示されてから用件を話します。切り替え中の音声は転送されません。
4. **暂停监听** で一時停止、**恢复监听** で再開します。**退出 Hi Skydive** でアプリを終了しても、Skydive の会話は続きます。

## 動作確認

アプリを一時停止してからターミナルで実行します。ターミナルにも別途権限が必要な場合があります。

```sh
./run --check
./run --dry-run
```

最初のコマンドは権限、モデル、アプリの状態を確認します。次のコマンドは合言葉を認識すると終了します。`./run --wake` は実際の音声セッションを開始します。`swift test` と `./test` で単体テストと合成音声テストを実行できます。

## プライバシーと制限

待機中は端末上で音声を解析します。周囲の音声でも起動する場合があります。話者認証は行いません。後続の会話には Skydive の権限と利用条件が適用されます。英語の操作ラベルが変わると自動操作に影響します。約 10 秒経っても開始しないときは **Speak to Skydive** を確認してください。

[設定とログイン時の起動](docs/setup.md) · [開発ガイド](docs/development.md) · [テスト](docs/testing.md)

## プルリクエストについて

外部からのプルリクエストは受け付けていません。アイデアがあれば、ぜひ[このリポジトリをフォーク](https://github.com/occcat/hi-skydive/fork)して、ご自身のバージョンでお試しください。
