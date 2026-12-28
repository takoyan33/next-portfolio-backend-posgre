# 認証設計書

## 概要

本 API では、メールアドレスとパスワードによるユーザー認証を行い、認証成功時に JWT を発行する。クライアントは発行された JWT を `Authorization` ヘッダーに設定し、書き込み API（作成・更新）とログイン状態の確認 API に送信する。一覧・詳細（GET）は公開で認証不要。ユーザー登録 API は閉鎖済みで常に 403 を返す。

認証方式は Bearer Token 認証とし、トークン形式は JWT を使用する。

## 使用技術

| 項目 | 内容 |
| --- | --- |
| 認証方式 | JWT Bearer 認証 |
| パスワード認証 | `has_secure_password` |
| パスワード保存方式 | `password_digest` にハッシュ化して保存 |
| JWT ライブラリ | `jwt` gem |
| JWT 署名アルゴリズム | `HS256` |
| トークン有効期限 | 発行から 24 時間 |

## 関連ファイル

| ファイル | 役割 |
| --- | --- |
| `app/controllers/api/v1/auth_controller.rb` | ユーザー登録（閉鎖済み・403）、ログイン、トークン検証 API を提供する |
| `config/initializers/rack_attack.rb` | ログイン試行のレート制限（rack-attack）を設定する |
| `app/controllers/concerns/authenticable.rb` | JWT の発行、復号、認証処理を共通化する |
| `app/models/user.rb` | ユーザー情報とパスワード認証のバリデーションを定義する |
| `config/routes.rb` | 認証 API のルーティングを定義する |
| `swagger.yaml` | 認証 API の OpenAPI 定義を管理する |

## ユーザーモデル

認証対象は `users` テーブルで管理する。

| カラム | 内容 | 制約 |
| --- | --- | --- |
| `id` | ユーザー ID | 主キー |
| `email` | メールアドレス | 必須、一意、メール形式 |
| `password_digest` | ハッシュ化済みパスワード | 必須 |
| `created_at` | 作成日時 | 必須 |
| `updated_at` | 更新日時 | 必須 |

`User` モデルでは `has_secure_password` を利用する。これにより、平文パスワードは保存せず、`password_digest` にハッシュ化された値を保存する。

パスワードは新規作成時、またはパスワード変更時に 6 文字以上である必要がある。

## 認証 API

### ユーザー新規登録（閉鎖済み）

| 項目 | 内容 |
| --- | --- |
| メソッド | `POST` |
| パス | `/api/v1/auth/register` |
| 認証 | 不要 |
| 概要 | 閉鎖済み。リクエスト内容によらず 403 を返し、ユーザーは作成されない |

書き込み API に認証を付けても誰でもアカウントを作れると意味がないため、登録は閉鎖している。ルート自体は残し、404 ではなく「意図的に閉鎖」であることが分かる 403 を返す。管理者ユーザーは Rails コンソール等で作成する。

レスポンス例:

```json
{
  "status": "ERROR",
  "message": "Registration is disabled",
  "errors": []
}
```

| ステータス | 内容 |
| --- | --- |
| `403 Forbidden` | 登録閉鎖（常時） |

### ログイン

| 項目 | 内容 |
| --- | --- |
| メソッド | `POST` |
| パス | `/api/v1/auth/login` |
| 認証 | 不要 |
| 概要 | メールアドレスとパスワードを検証し、成功時に JWT を返却する |

リクエスト例:

```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

成功レスポンス例:

```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9.example.jwt",
  "user": {
    "id": 1,
    "email": "user@example.com"
  }
}
```

失敗レスポンス例:

```json
{
  "status": "ERROR",
  "message": "Invalid email or password",
  "errors": []
}
```

| ステータス | 内容 |
| --- | --- |
| `200 OK` | ログイン成功 |
| `401 Unauthorized` | メールアドレスまたはパスワードが不正 |
| `429 Too Many Requests` | レート制限超過（`Retry-After` ヘッダー付き） |

#### レート制限（rack-attack）

ログイン試行には `config/initializers/rack_attack.rb` でレート制限を設定している。

| 単位 | 上限 |
| --- | --- |
| email 単位 | 5 分間に 10 回まで |
| IP 単位 | 5 分間に 30 回まで |

ログインはフロントの BFF 経由でも届き IP が共有されうるため、主制限は email 単位、IP は緩めにしている。超過時は `429` + ERROR 形式を返し、`Retry-After` ヘッダーを付ける。カウントはプロセス内メモリ（Render 単一インスタンス前提）で、複数インスタンス化する場合は Redis 等の共有ストアへ移行が必要。

### トークン検証

| 項目 | 内容 |
| --- | --- |
| メソッド | `GET` |
| パス | `/api/v1/auth/validate` |
| 認証 | 必要 |
| 概要 | ログイン中の JWT が有効か確認する |

リクエストヘッダー:

```http
Authorization: Bearer <token>
```

成功レスポンス例:

```json
{
  "message": "Token is valid",
  "user": {
    "id": 1,
    "email": "user@example.com"
  }
}
```

失敗レスポンス例:

```json
{
  "status": "ERROR",
  "message": "Not Authorized",
  "errors": []
}
```

| ステータス | 内容 |
| --- | --- |
| `200 OK` | トークンが有効 |
| `401 Unauthorized` | トークンが未設定、無効、期限切れ、または対象ユーザーが存在しない |

## JWT 設計

### トークン発行

JWT は `Authenticable#encode_token` で発行する。

ペイロードには以下を含める。

| キー | 内容 |
| --- | --- |
| `user_id` | 認証対象ユーザーの ID |
| `exp` | トークン有効期限の UNIX タイムスタンプ |

有効期限はデフォルトで `24.hours.from_now` とする。

### 署名キー

JWT の署名キーは以下の優先順で取得する。

| 優先順位 | 取得元 |
| --- | --- |
| 1 | 環境変数 `JWT_SECRET_KEY` |
| 2 | `Rails.application.credentials.jwt_secret_key` |

署名キーが漏洩すると JWT を偽造できるため、リポジトリには含めず、環境変数または Rails credentials で管理する。署名キーが未設定の場合は空鍵で署名・検証しないよう fail-closed とし、テスト環境のみテスト専用鍵にフォールバックする。

### トークン検証

JWT は `Authenticable#decode_token` で復号する。復号時は `HS256` を指定し、署名と有効期限を検証する。

復号に成功した場合、ペイロードの `user_id` から `User` を検索し、存在するユーザーを `current_user` として扱う。

## 認証処理フロー

### 登録フロー（閉鎖済み）

1. クライアントが `/api/v1/auth/register` にリクエストする。
2. API はユーザーを作成せず、常に `403 Forbidden` + ERROR 形式を返却する。
3. 管理者ユーザーは Rails コンソール等で作成する。

### ログインフロー

1. クライアントが `/api/v1/auth/login` に `email` と `password` を送信する。
2. API が `email` でユーザーを検索する。
3. `has_secure_password` の `authenticate` でパスワードを検証する。
4. 認証成功時、ユーザー ID を含む JWT を発行する。
5. API が JWT とユーザー情報を返却する。
6. 認証失敗時、`401 Unauthorized` を返却する。

### トークン検証フロー

1. クライアントが `/api/v1/auth/validate` に `Authorization: Bearer <token>` を付けてリクエストする。
2. API が `Authorization` ヘッダーからトークン部分を取得する。
3. JWT の署名と有効期限を検証する。
4. ペイロード内の `user_id` からユーザーを検索する。
5. ユーザーが存在する場合、ログイン中ユーザーとしてユーザー情報を返却する。
6. トークンが無効、期限切れ、未設定、またはユーザーが存在しない場合は `401 Unauthorized` を返却する。

## セキュリティ方針

| 項目 | 方針 |
| --- | --- |
| パスワード保存 | 平文保存せず、`password_digest` にハッシュ化して保存する |
| ログイン失敗時のメッセージ | メールアドレスとパスワードのどちらが誤っているかは返さない |
| トークン送信方法 | `Authorization` ヘッダーに `Bearer <token>` 形式で送信する |
| トークン有効期限 | 24 時間で失効させる |
| 署名キー管理 | `JWT_SECRET_KEY` または Rails credentials で管理する。未設定時は fail-closed |
| ユーザー登録 | 閉鎖済み（常に 403）。管理者はコンソール等で作成する |
| ログイン試行制限 | rack-attack で email 単位 5 分 10 回 / IP 単位 5 分 30 回、超過時 429 |
| 書き込み API | 作成・更新は JWT 必須、一覧・詳細は公開 |

## 現在の保護対象

全リソース（histories / jobs / licenses / portfolios / front_skills / back_skills / infra_skills / other_skills / profiles）の作成・更新に `before_action :authenticate_request, only: %i[create update destroy]` を設定し、JWT 認証を必須化している（ルート未定義の posts も念のため設定）。一覧・詳細（GET）は公開のまま。

| メソッド | パス | 認証 |
| --- | --- | --- |
| `GET` | `/api/v1/<リソース>` / `/api/v1/<リソース>/:id` | 不要（公開） |
| `POST` | `/api/v1/<リソース>` | JWT 必須 |
| `PATCH` / `PUT` | `/api/v1/<リソース>/:id` | JWT 必須 |
| `GET` | `/api/v1/auth/validate` | JWT 必須 |
| `POST` | `/api/v1/auth/login` | 不要（レート制限あり） |
| `POST` | `/api/v1/auth/register` | 不要（閉鎖済み・403） |

認証ヘッダーは `Authorization: Bearer <JWT>` 形式のみ受け付け、Bearer スキーム以外（生トークン等）は拒否する。未認証・無効トークンは `401` + ERROR 形式を返す。

リソースごとの詳細は [エンドポイント別ドキュメント](endpoints/README.md) を参照。

### デプロイ順序（重要）

**フロントエンド（nextjs-portfolio #244、JWT 転送）を先にデプロイしてから、このバックエンド（#20）をデプロイすること。** 先にバックエンドだけデプロイすると、管理画面からの作成・更新がすべて 401 になり編集できなくなる。先にフロントをデプロイすれば、旧バックエンドは `Authorization` ヘッダーを無視するので管理画面はそのまま動く。一覧・詳細（GET）は公開のままなので公開サイトの表示には影響しない。

## エラー設計

エラー時は共通形式 `{ status: 'ERROR', message, errors }` を返す。バリデーション失敗時は `errors` が属性名 → メッセージ配列、それ以外は空配列。

```json
{
  "status": "ERROR",
  "message": "Validation failed",
  "errors": { "title": ["can't be blank"] }
}
```

| ケース | ステータス | レスポンス |
| --- | --- | --- |
| ログイン失敗 | `401 Unauthorized` | `{ "status": "ERROR", "message": "Invalid email or password", "errors": [] }` |
| トークン未設定・不正・期限切れ | `401 Unauthorized` | `{ "status": "ERROR", "message": "Not Authorized", "errors": [] }` |
| ユーザー登録（閉鎖済み） | `403 Forbidden` | `{ "status": "ERROR", "message": "Registration is disabled", "errors": [] }` |
| ログインのレート制限超過 | `429 Too Many Requests` | ERROR 形式 + `Retry-After` ヘッダー |
| 作成・更新のバリデーション失敗 | `422 Unprocessable Entity` | `{ "status": "ERROR", "message": "Validation failed", "errors": { 属性名 => [メッセージ, ...] } }` |
| リクエスト不正 / 未検出 / 競合 | `400` / `404` / `409` | 同じ ERROR 形式 |

以前は作成・更新の失敗でも `200` + `status: SUCCESS` を返していたが、`422` + ERROR 形式に統一した。成功時のレスポンス形式は変更していない。

## OpenAPI 連携

`swagger.yaml` では Bearer 認証を `bearerAuth` として定義する。

```yaml
securitySchemes:
  bearerAuth:
    type: http
    scheme: bearer
    bearerFormat: JWT
```

認証が必要な API には以下を設定する。

```yaml
security:
  - bearerAuth: []
```

現在は `/api/v1/auth/validate` と全リソースの書き込み操作（POST / PATCH）に設定している。register は 403、ErrorResponse スキーマは新形式（`status` / `message` / `errors`）に更新済み。

## 今後の検討事項

| 項目 | 内容 |
| --- | --- |
| リフレッシュトークン | 長期ログインが必要な場合に導入を検討する |
| ログアウト | JWT をサーバー側で無効化する場合、ブラックリスト管理などを検討する |
| レスポンス文言 | `Token is valid` などの英語メッセージを日本語に統一するか検討する |
| HTTPS | 本番環境では JWT を含む通信を HTTPS に限定する |
