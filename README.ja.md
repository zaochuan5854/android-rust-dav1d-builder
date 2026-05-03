# Android Rust dav1d Builder

このプロジェクトは、Rustで書かれたライブラリをAndroid向けにクロスコンパイルするためのDockerベースのビルド環境を提供します。dav1d（AV1デコーダー）を静的ライブラリとしてビルドし、Rustプロジェクトで使用できるようにします。

## 概要

このツールは、Android NDKとdav1dを統合したDockerコンテナを使用して、RustライブラリをARM64およびx86_64アーキテクチャ向けにビルドします。ビルドされたライブラリはAndroidアプリのJNIライブラリとして使用できます。

## 前提条件

- Dockerがインストールされていること
- Rustがホストマシンにインストールされていること（オプション、コンテナ内で使用可能）

## インストールとセットアップ

1. このリポジトリをクローンまたはダウンロードします。

2. ビルドスクリプトを実行してDockerイメージを作成します：

   ```bash
   ./build.sh
   ```

   ### ビルドオプション

   - `--ndk <ver>`: 使用するAndroid NDKのバージョン（デフォルト: r27d）
   - `--api <level>`: ターゲットとするAndroid APIレベル（デフォルト: 24）
   - `--dav1d <ver>`: 使用するdav1dのバージョン（デフォルト: 1.5.2）

   例:
   ```bash
   ./build.sh --ndk r27d --api 24 --dav1d 1.5.2
   ```

## 使用方法

### 1. プロジェクトの準備

プロジェクトの`Cargo.toml`でdav1dを依存関係として追加してください：

```toml
[dependencies]
dav1d-sys = "0.x.x"
```

### 2. ビルド実行

Dockerコンテナを起動してビルドを実行します。プロジェクトのルートディレクトリを`/app`にバインドマウントしてください：

```bash
docker run -v $(pwd):/app avis-native-dev --arm --x86
```

#### オプション

- `--arm`: aarch64-linux-android（ARM64）ターゲット向けビルド
- `--x86`: x86_64-linux-android（x86_64）ターゲット向けビルド

両方のターゲットを指定することで、複数のアーキテクチャ向けにビルドできます。

### 3. 出力

ビルドされたライブラリは`android/app/src/main/jniLibs/`ディレクトリに出力されます：
- `arm64-v8a/`: ARM64
- `x86_64/`: x86_64

## プロジェクト構造

- `build.sh`: Dockerイメージのビルドスクリプト
- `Dockerfile`: ビルド環境のDockerfile（Rust開発環境 + Android NDK + dav1d）
- `entrypoint.sh`: コンテナ内でのビルド実行スクリプト

## 技術詳細

- **ベースイメージ**: MicrosoftのRust Dev Container (dev-bookworm)
- **クロスコンパイルツール**: cargo-ndk
- **デコーダー**: dav1d (AV1デコーダー)
- **サポートアーキテクチャ**: ARM64, x86_64
- **ライブラリ形式**: 動的ライブラリ (.so)

## トラブルシューティング

- Dockerイメージのビルドに失敗する場合: NDKバージョンやdav1dバージョンを確認してください。
- ビルドエラー: Rustプロジェクトの依存関係が正しく設定されているか確認してください。

## 貢献

バグ報告や機能リクエストはGitHubのIssueでお願いします。プルリクエストも歓迎します。

## 関連プロジェクト

- [dav1d](https://code.videolan.org/videolan/dav1d) - AV1デコーダー
- [cargo-ndk](https://github.com/bbqsrc/cargo-ndk) - RustのAndroidクロスコンパイルツール