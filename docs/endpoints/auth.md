# 認証（`/api/v1/auth`）

## メソッド一覧

| メソッド | パス | 認証 | 概要 |
| --- | --- | --- | --- |
| `POST` | `/api/v1/auth/register` | 不要 | ユーザー登録（**閉鎖済み・常に 403**） |
| `POST` | `/api/v1/auth/login` | 不要 | ログインして JWT を取得（レート制限あり） |
| `GET` | `/api/v1/auth/validate` | **JWT 必須** | ログイン中トークンの有効性を確認 |

## ユーザー登録（閉鎖済み）

書き込み API に認証を付けても誰でもアカウントを作れると意味がないため、登録は閉鎖している。リクエスト内容によらず `403 Forbidden` を返し、ユーザーは作成されない。管理者ユーザーは Rails コンソール等で作成する。

```json
{
  "status": "ERROR",
  "message": "Registration is disabled",
  "errors": []
}
```

## ログイン

リクエスト:

```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

成功時 `200 OK`:

```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9.example.jwt",
  "user": { "id": 1, "email": "user@example.com" }
}
```

- JWT の有効期限は発行から 24 時間。書き込み API には `Authorization: Bearer <token>` で送る。
- 失敗時は `401 Unauthorized` + `{ "status": "ERROR", "message": "Invalid email or password", "errors": [] }`。メールアドレスとパスワードのどちらが誤っているかは返さない。

### レート制限（rack-attack）

ログイン試行には `config/initializers/rack_attack.rb` でレート制限を設定している。

| 単位 | 上限 |
| --- | --- |
| email 単位 | 5 分間に 10 回まで |
| IP 単位 | 5 分間に 30 回まで |

- ログインはフロントの BFF 経由でも届き IP が共有されうるため、主制限は email 単位、IP は緩めにしている。
- 超過時は `429 Too Many Requests` + ERROR 形式を返し、`Retry-After` ヘッダーを付ける。
- カウントはプロセス内メモリ（Render 単一インスタンス前提）。複数インスタンス化する場合は Redis 等の共有ストアへ移行が必要。

## トークン検証

`Authorization: Bearer <token>` を付けてリクエストする。Bearer スキーム以外（生トークン等）は受け付けない。

成功時 `200 OK`:

```json
{
  "message": "Token is valid",
  "user": { "id": 1, "email": "user@example.com" }
}
```

失敗時（未設定・無効・期限切れ・対象ユーザーなし）は `401 Unauthorized` + `{ "status": "ERROR", "message": "Not Authorized", "errors": [] }`。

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

| `403 Forbidden` | ユーザー登録（閉鎖済み） |
| `429 Too Many Requests` | ログインのレート制限超過（`Retry-After` ヘッダー付き） |

## デプロイ順序（重要）

書き込み API の JWT 認証必須化に伴い、**フロントエンド（nextjs-portfolio #244、JWT 転送）を先にデプロイしてから、このバックエンド（#20）をデプロイする**こと。

- 先にバックエンドだけデプロイすると、管理画面からの作成・更新がすべて `401` になり編集できなくなる。
- 先にフロントをデプロイすれば、旧バックエンドは `Authorization` ヘッダーを無視するので管理画面はそのまま動く。
- 一覧・詳細（GET）は公開のままなので、公開サイトの表示には影響しない。

## 関連

- [エンドポイント索引](README.md)
- [認証設計書](../auth_design.md)
- OpenAPI 定義: リポジトリ直下 `swagger.yaml`
