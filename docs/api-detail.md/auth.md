# 目次

- API-000 GET /healthcheck
- API-001 POST /api/v1/auth/register
- API-002 POST /api/v1/auth/login
- API-003 GET /api/v1/auth/validate

---

# API-000 ヘルスチェック

## API情報

| 項目           | 内容             |
| -------------- | ---------------- |
| API番号        | API-000          |
| API名          | ヘルスチェック   |
| メソッド       | GET              |
| エンドポイント | `/healthcheck`   |
| 認証           | 不要             |
| Content-Type   | application/json |

---

## 概要

APIサーバーが正常に起動しているか確認するためのエンドポイントです。
監視ツールやロードバランサーからの疎通確認にも利用します。

---

## 処理概要

1. GETリクエストを受け付ける
2. サーバーが正常に起動していることを確認する
3. 現在時刻を取得する
4. ステータス情報を返却する

---

## Request

### Path Parameter

なし

### Query Parameter

なし

### Request Body

なし

---

## バリデーション

なし

---

## 処理内容

- サーバーの稼働状態を確認する
- 現在時刻を取得する
- ステータス情報をJSON形式で返却する

---

## Response

### HTTP 200 OK

```json
{
  "status": "OK",
  "message": "API is running.",
  "timestamp": "2026-08-04T14:00:00.000Z"
}
```

### レスポンス項目

| 項目      | 型     | 説明                        |
| --------- | ------ | --------------------------- |
| status    | string | APIの状態                   |
| message   | string | 実行結果メッセージ          |
| timestamp | string | サーバー時刻（ISO8601形式） |

---

## HTTPステータス

| ステータス | 内容           |
| ---------- | -------------- |
| 200        | 正常終了       |
| 500        | サーバーエラー |

---

## エラー

### HTTP 500 Internal Server Error

```json
{
  "message": "サーバーエラーが発生しました。"
}
```

---

## 処理フロー

```text
Client
   │
   │ GET /healthcheck
   ▼
API Server
   │
   ├─ サーバー起動確認
   ├─ 現在時刻取得
   ▼
200 OK
```

---

## 備考

- 認証不要
- データベースへのアクセスは行わない
- サーバーの生存確認（Health Check）を目的としたAPI
- ロードバランサーや監視システムから定期的に呼び出されることを想定

---

# API-001 POST /api/v1/auth/register

## API情報

| 項目           | 内容                    |
| -------------- | ----------------------- |
| API番号        | API-001                 |
| API名          | ユーザー登録            |
| メソッド       | POST                    |
| エンドポイント | `/api/v1/auth/register` |
| 認証           | 不要                    |
| Content-Type   | application/json        |

---

## 概要

新規ユーザーを登録し、JWTトークンを発行するエンドポイントです。

---

## 処理概要

1. POSTリクエストを受け付ける
2. リクエストパラメータ（`email`, `password`）を取得する
3. ユーザーを作成する
4. JWTトークンを生成する
5. トークンおよびユーザー情報を返却する

---

## Request

### Path Parameter

なし

### Query Parameter

なし

### Request Body

```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

### パラメータ項目

| 項目     | 型     | 必須 | 説明           |
| -------- | ------ | ---- | -------------- |
| email    | string | ◯    | メールアドレス |
| password | string | ◯    | パスワード     |

---

## バリデーション

- メールアドレスが必須かつ有効なフォーマットであること
- メールアドレスが重複していないこと
- パスワードが必須であること

---

## 処理内容

- リクエストパラメータの検証を行う
- ユーザーをデータベースに新規作成する
- 作成したユーザーのIDをもとにJWTトークンを生成する
- トークンおよびユーザー情報をJSON形式で返却する

---

## Response

### HTTP 201 Created

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "email": "user@example.com"
  }
}
```

### レスポンス項目

| 項目       | 型      | 説明                  |
| ---------- | ------- | --------------------- |
| token      | string  | 生成されたJWTトークン |
| user       | object  | ユーザー情報          |
| user.id    | integer | ユーザーID            |
| user.email | string  | メールアドレス        |

---

## HTTPステータス

| ステータス | 内容                                       |
| ---------- | ------------------------------------------ |
| 201        | 正常作成（登録成功）                       |
| 400        | リクエストエラー（バリデーションエラー等） |
| 500        | サーバーエラー                             |

---

## エラー

### HTTP 400 Bad Request

```json
{
  "message": "Validation failed: Email has already been taken"
}
```

### HTTP 500 Internal Server Error

```json
{
  "message": "サーバーエラーが発生しました。"
}
```

---

## 処理フロー

```text
Client
   │
   │ POST /api/v1/auth/register
   ▼
API Server
   │
   ├─ パラメータのバリデーション
   ├─ Userデータ作成 (User.create!)
   ├─ JWTトークン生成
   ▼
201 Created
```

---

## 備考

- パスワードなどの機密情報はレスポンスに含まれません。

---

# API-002 POST /api/v1/auth/login

## API情報

| 項目           | 内容                 |
| -------------- | -------------------- |
| API番号        | API-002              |
| API名          | ログイン             |
| メソッド       | POST                 |
| エンドポイント | `/api/v1/auth/login` |
| 認証           | 不要                 |
| Content-Type   | application/json     |

---

## 概要

登録済みのユーザーの認証を行い、JWTトークンを発行するエンドポイントです。

---

## 処理概要

1. POSTリクエストを受け付ける
2. リクエストパラメータ（`email`, `password`）を取得する
3. メールアドレスをもとにユーザーを検索する
4. パスワードの一致確認（認証）を行う
5. 認証成功時、JWTトークンを生成して返却する

---

## Request

### Path Parameter

なし

### Query Parameter

なし

### Request Body

```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

### パラメータ項目

| 項目     | 型     | 必須 | 説明           |
| -------- | ------ | ---- | -------------- |
| email    | string | ◯    | メールアドレス |
| password | string | ◯    | パスワード     |

---

## バリデーション

- リクエストパラメータが存在すること

---

## 処理内容

- 送信されたメールアドレスでユーザーを検索する
- ユーザーが存在し、かつパスワードが一致するか検証する
- 認証成功時、JWTトークンを生成し、トークンおよびユーザー情報をJSON形式で返却する
- 認証失敗時、401エラーを返却する

---

## Response

### HTTP 200 OK

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "email": "user@example.com"
  }
}
```

### レスポンス項目

| 項目       | 型      | 説明                  |
| ---------- | ------- | --------------------- |
| token      | string  | 生成されたJWTトークン |
| user       | object  | ユーザー情報          |
| user.id    | integer | ユーザーID            |
| user.email | string  | メールアドレス        |

---

## HTTPステータス

| ステータス | 内容                     |
| ---------- | ------------------------ |
| 200        | 正常終了（ログイン成功） |
| 401        | 認証エラー               |
| 500        | サーバーエラー           |

---

## エラー

### HTTP 401 Unauthorized

```json
{
  "error": "Invalid email or password"
}
```

### HTTP 500 Internal Server Error

```json
{
  "message": "サーバーエラーが発生しました。"
}
```

---

## 処理フロー

```text
Client
   │
   │ POST /api/v1/auth/login
   ▼
API Server
   │
   ├─ emailでユーザー検索
   ├─ パスワード照合 (has_secure_password)
   ├─ [成功] JWTトークン生成
   ▼
200 OK
```

---

## 備考

- セキュリティ上の理由から、ログイン失敗時はメールアドレスとパスワードのどちらが不一致であるかを明示しません。

---

# API-003 GET /api/v1/auth/validate

## API情報

| 項目           | 内容                    |
| -------------- | ----------------------- |
| API番号        | API-003                 |
| API名          | トークン検証            |
| メソッド       | GET                     |
| エンドポイント | `/api/v1/auth/validate` |
| 認証           | 必要 (JWT)              |
| Content-Type   | application/json        |

---

## 概要

送られたJWTトークンが有効であるかを検証し、トークンに対応するユーザー情報を返すエンドポイントです。

---

## 処理概要

1. GETリクエストを受け付ける（ヘッダーから認証トークンを取得）
2. 事前処理（`Authenticable`）にてJWTトークンの有効性を検証する
3. トークンが有効な場合、該当するユーザー情報を取得する
4. 検証結果とユーザー情報を返却する

---

## Request

### Header Parameter

| 項目          | 内容                 | 必須 | 説明                               |
| ------------- | -------------------- | ---- | ---------------------------------- |
| Authorization | Bearer `<JWT_TOKEN>` | ◯    | リクエスト時に送るアクセストークン |

### Path Parameter

なし

### Query Parameter

なし

### Request Body

なし

---

## バリデーション

- `Authorization` ヘッダーに有効なJWTトークンが含まれていること

---

## 処理内容

- リクエストヘッダーから受け取ったJWTトークンをデコード・検証する
- トークン内の `user_id` からカレントユーザー（`current_user`）を取得する
- トークンが有効であれば、メッセージとユーザー情報をJSON形式で返却する

---

## Response

### HTTP 200 OK

```json
{
  "message": "Token is valid",
  "user": {
    "id": 1,
    "email": "user@example.com"
  }
}
```

### レスポンス項目

| 項目       | 型      | 説明                   |
| ---------- | ------- | ---------------------- |
| message    | string  | 検証結果メッセージ     |
| user       | object  | 認証されたユーザー情報 |
| user.id    | integer | ユーザーID             |
| user.email | string  | メールアドレス         |

---

## HTTPステータス

| ステータス | 内容                               |
| ---------- | ---------------------------------- |
| 200        | 正常終了（トークン有効）           |
| 401        | 認証エラー（トークン無効・未送信） |
| 500        | サーバーエラー                     |

---

## エラー

### HTTP 401 Unauthorized

```json
{
  "error": "Unauthorized"
}
```

### HTTP 500 Internal Server Error

```json
{
  "message": "サーバーエラーが発生しました。"
}
```

---

## 処理フロー

```text
Client
   │
   │ GET /api/v1/auth/validate
   │ Authorization: Bearer <JWT_TOKEN>
   ▼
API Server
   │
   ├─ [Authenticable] トークンのデコードおよび検証
   ├─ [Authenticable] current_userの取得
   ▼
200 OK
```

---

## 備考

- このエンドポイントを実行するには、`Authorization` ヘッダーによる認証情報が必要です。
