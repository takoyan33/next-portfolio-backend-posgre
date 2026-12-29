# 制作実績（`/api/v1/portfolios`）

## メソッド一覧

| メソッド | パス | 認証 | 概要 |
| --- | --- | --- | --- |
| `GET` | `/api/v1/portfolios` | 不要（公開） | 制作実績一覧を取得 |
| `GET` | `/api/v1/portfolios/:id` | 不要（公開） | 制作実績詳細を取得 |
| `POST` | `/api/v1/portfolios` | **JWT 必須** | 制作実績を新規作成 |
| `PATCH` / `PUT` | `/api/v1/portfolios/:id` | **JWT 必須** | 制作実績を更新 |

- 書き込み（作成・更新）は `Authorization: Bearer <JWT>` が必須。未認証・無効トークンは `401` を返す。
- 読み取り（一覧・詳細）は公開で、認証ヘッダーは不要。
- 削除（`DELETE`）のルートは未定義。

## リクエスト形式（作成・更新）

`Content-Type: application/json` で、ルートキー `portfolio` の下に項目を送る。

```json
{
  "portfolio": { "name": "...", "date": "...", "tag": [] }
}
```

許可される項目（Strong Parameters）:

| 項目 |
| --- |
| `name` |
| `date` |
| `tag[]` |
| `topImg` |
| `front_url` |
| `back_url` |
| `front_github` |
| `back_github` |
| `color` |
| `about` |
| `aboutImg` |
| `function` |
| `functionImg` |
| `appeal` |
| `appealImg` |
| `body_markdown` |
| `front_skill[]` |
| `back_skill[]` |
| `infra_skill[]` |
| `time` |
| `prev_title` |
| `prev_article_id` |
| `next_title` |
| `next_article_id` |

## レスポンス形式

成功時は `200 OK` で共通形式を返す（作成時も `201` ではなく `200`）。

```json
{
  "status": "SUCCESS",
  "data": { "id": 1, "...": "..." }
}
```

- 一覧: `data` は配列。
- 詳細・作成: `data` は対象レコード。
- 更新: `message: "Updated the portfolio"` が付き、`data` は更新後レコード。
- レコードには `id`, `created_at`, `updated_at` が含まれる。

## エラー形式

エラー時は共通形式 `{ status: 'ERROR', message, errors }` を返す。

```json
{
  "status": "ERROR",
  "message": "Validation failed",
  "errors": { "title": ["can't be blank"] }
}
```

| ステータス | ケース |
| --- | --- |
| `400 Bad Request` | リクエスト不正（パラメータ不足等） |
| `401 Unauthorized` | 書き込み時に JWT 未設定・無効・期限切れ（`message: "Not Authorized"`, `errors: []`） |
| `404 Not Found` | 指定 `id` のレコードが存在しない |
| `409 Conflict` | 競合（重複等） |
| `422 Unprocessable Entity` | バリデーション失敗。`errors` は属性名 → メッセージ配列 |

## 関連

- [エンドポイント索引](README.md)
- [認証設計書](../auth_design.md)
- OpenAPI 定義: リポジトリ直下 `swagger.yaml`
