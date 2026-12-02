# Feature・配布設計

## Feature

IDはdev-tools、初期版は1.0.0。Debian/Ubuntuのapt-getとroot権限を前提とする。
Git、SSH、curl、ripgrep、jq、less、procps（ps）、Node.js、npmをディストリビューションのパッケージで導入する。
Codex CLIはnpmでグローバルインストールする。

- codexVersion: 既定0.173.0。完全なx.y.zまたはlatestのみ受け付ける。
- installPostgresqlClient: 既定false。trueでpostgresql-clientを追加する。

VSCode拡張はFeatureのcustomizations.vscode.extensionsに定義する。
Python・Pylance・Black・Flake8・isort・debugpyは各Pythonプロジェクトに配置する。

## 配布と更新

配布先はghcr.io/nokhysh/devcontainer-features/dev-tools。
CIはpython:3.12-slimを基盤にFeatureテストを実行し、成功後のみdevcontainers/actionで公開する。
バージョンはFeatureメタデータで管理し、既存版を書き換えない。
利用側は:1で互換更新を取得し、必要に応じて完全バージョンへ固定する。
公開パッケージは匿名取得できる。非公開の場合は取得用のGHCR認証を各PCに設定する。

## 検証

既定ツールのコマンド存在、Codex起動、Git初期化、PostgreSQLオプションをFeatureテストで確認する。
GHCRへ公開したFeatureをmini-fisheryの構成で取得・ビルドできることを別途確認する。

## 認証

GitHub Actionsはpackages:writeとcontents:readの権限を使う。
CodexログインやGitリモート認証は利用環境で行い、トークン・SSH秘密鍵・個人設定はFeatureへ含めない。

## Codexのプロセス確認依存

1.0.1でprocpsを追加する。Codexの通常起動はバックグラウンドapp-serverのPID確認にpsを使うため、--versionの成功だけでは起動検証にならない。テストではpsによる実プロセス照会と、隔離したCODEX_HOMEでのデーモン起動・終了も確認する。
