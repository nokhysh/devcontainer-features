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

## 別プロジェクトの設定を自動生成する

VSCodeの`Dev Containers: Add Dev Container Configuration Files...`でワークスペースへの追加を選び、テンプレート選択欄へ次のIDを入力する。

- 新規開発環境: `ghcr.io/nokhysh/devcontainer-templates/shared-tools:1`
- 既存Docker Compose: `ghcr.io/nokhysh/devcontainer-templates/shared-compose:1`

`Use ... as template...`を選ぶと、質問への回答から`.devcontainer/devcontainer.json`が生成される。
新規環境では言語に合うイメージを選び、既存Composeではファイル名・サービス名・コンテナ内のソース共有先を指定する。
必要な言語拡張やアプリの依存ライブラリはプロジェクト側で設定する。
生成後は`Dev Containers: Reopen in Container`を実行する。ロックファイルは構築時に生成される。
既存のdevcontainer.jsonがあるプロジェクトへテンプレートを再適用しない。
フォルダを開くだけで設定ファイルが作られる仕組みではなく、初回の設定追加操作から自動生成する。

CLIの実処理とVSCode拡張の確認範囲は[開発ツールの検証](docs/03_詳細設計/検証.md)に記録する。
