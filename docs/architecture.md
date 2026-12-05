# システム構成図

この図は、バックエンドリポジトリから確認できる構成とフロントエンドの公開先を示します。

```mermaid
flowchart LR
  visitor["閲覧者"] --> frontend["Next.js フロントエンド<br/>Vercel"]
  frontend -->|"HTTPS / JSON"| api["Rails API<br/>Render"]
  api -->|"Active Record / PostgreSQL"| database["Neon PostgreSQL"]
  api -->|"JWT 署名・検証"| auth["JWT_SECRET_KEY または Rails credentials"]
```

## 各コンポーネント

| コンポーネント | 役割 | 参照先 |
| --- | --- | --- |
| フロントエンド | 制作実績などを表示し、API を呼び出す | [nextjs-portfolio](https://github.com/takoyan33/nextjs-portfolio) |
| Rails API | `/api/v1` の JSON 応答と認証処理を提供する | [`config/routes.rb`](../config/routes.rb) |
| Neon PostgreSQL | 制作実績、経歴、スキル、ユーザーなどを保存する | [ER 図](er_diagram.md) |
| Render | Docker イメージで API を稼働させる | [`render.yaml`](../render.yaml) |

`AuthController#validate` は JWT を検証します。現状、その他のリソース API には認証フィルタが設定されていません。認証方式の詳細は[認証設計書](auth_design.md)を参照してください。
