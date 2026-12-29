# エンドポイント別ドキュメント索引

リソース単位でドキュメントを分けている。GET / POST 等のメソッド違いは同じファイルにまとめている。

## 共通ルール

- 読み取り（一覧・詳細の `GET`）は公開で認証不要。
- 書き込み（作成 `POST` / 更新 `PATCH`・`PUT`）は `Authorization: Bearer <JWT>` が必須。未認証・無効トークンは `401`。
- ユーザー登録（`POST /api/v1/auth/register`）は閉鎖済みで常に `403`。
- ログインにはレート制限（email 単位 5 分 10 回 / IP 単位 5 分 30 回、超過時 `429` + `Retry-After`）がある。
- 成功レスポンスは `{ status: 'SUCCESS', data }`、エラーレスポンスは `{ status: 'ERROR', message, errors }` 形式。バリデーション失敗は `422`。
- デプロイ順序: フロントエンド（JWT 転送）を先にデプロイしてから、このバックエンドをデプロイすること。逆順だと管理画面の編集がすべて `401` になる。

## 一覧

| リソース | パス | メソッド・認証 |
| --- | --- | --- |
| [認証](auth.md) | `/api/v1/auth/*` | register（403）/ login（レート制限）/ validate（JWT必須） |
| [経歴](histories.md) | `/api/v1/histories` | GET（公開）/ POST・PATCH（JWT必須） |
| [職歴](jobs.md) | `/api/v1/jobs` | GET（公開）/ POST・PATCH（JWT必須） |
| [資格](licenses.md) | `/api/v1/licenses` | GET（公開）/ POST・PATCH（JWT必須） |
| [制作実績](portfolios.md) | `/api/v1/portfolios` | GET（公開）/ POST・PATCH（JWT必須） |
| [フロントエンドスキル](front_skills.md) | `/api/v1/front_skills` | GET（公開）/ POST・PATCH（JWT必須） |
| [バックエンドスキル](back_skills.md) | `/api/v1/back_skills` | GET（公開）/ POST・PATCH（JWT必須） |
| [インフラスキル](infra_skills.md) | `/api/v1/infra_skills` | GET（公開）/ POST・PATCH（JWT必須） |
| [その他スキル](other_skills.md) | `/api/v1/other_skills` | GET（公開）/ POST・PATCH（JWT必須） |
| [プロフィール](profiles.md) | `/api/v1/profiles` | GET（公開）/ POST・PATCH（JWT必須） |
| [投稿](posts.md) | `/api/v1/posts` | GET 一覧のみ（公開） |

## 関連ドキュメント

- [認証設計書](../auth_design.md)
- [REST API 設計ルール](../api.md)
- OpenAPI 定義: リポジトリ直下 `swagger.yaml`
