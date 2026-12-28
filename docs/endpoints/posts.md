# 投稿（`/api/v1/posts`）

## メソッド一覧

| メソッド | パス | 認証 | 概要 |
| --- | --- | --- | --- |
| `GET` | `/api/v1/posts` | 不要（公開） | 投稿一覧を取得 |

- ルート定義は一覧取得（`index`）のみ。詳細・作成・更新・削除のルートは未定義（コントローラにはアクションがあるが到達できない）。
- 書き込みアクションには念のため JWT 認証が設定されているが、現状ルートがないため利用できない。

## レスポンス形式

成功時は `200 OK`。

```json
{
  "status": "SUCCESS",
  "data": [{ "id": 1, "title": "..." }]
}
```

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
