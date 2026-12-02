# devcontainer-features

複数プロジェクトで共有する開発ツールをDev Container Featureとして管理する。

各プロジェクトの`.devcontainer/devcontainer.json`からGHCRを参照する。

```json
{
  "features": {
    "ghcr.io/nokhysh/devcontainer-features/dev-tools:1": {}
  }
}
```

PostgreSQLを使うプロジェクトは`"installPostgresqlClient": true`を指定する。
Pythonなどの言語、アプリ依存ライブラリ、Compose構成、作業フォルダは各プロジェクトで管理する。
共通の`setup-dev-tools.sh`を各プロジェクトへ複製する必要はない。

mainへの変更はGitHub Actionsで検証後、GHCRへ自動公開する。
公開済みFeatureの内容を変更するときは`src/dev-tools/devcontainer-feature.json`のversionも更新する。
`:1`は同じメジャーバージョンの更新を取得する。既存コンテナへの反映はRebuild Containerで行う。
固定する場合は`:1.0.0`など完全なバージョンを指定する。

Codexは初回利用時にコンテナ側でサインインする。認証情報はFeatureに含めない。

設計と運用の詳細は[docs/README.md](docs/README.md)を参照。
