# To You Design API

制作実績、経歴、スキルを掲載するポートフォリオサイトのバックエンドです。Ruby on Rails の API と PostgreSQL でコンテンツを管理し、Next.js のフロントエンドに JSON を提供します。

**公開サイト:** [To You Design](https://to-you-design.vercel.app/)

**フロントエンドのソース:** [nextjs-portfolio](https://github.com/takoyan33/nextjs-portfolio)

**バックエンドのソース:** [next-portfolio-backend-posgre](https://github.com/takoyan33/next-portfolio-backend-posgre)

## このリポジトリで実装したこと

- 制作実績、経歴、職歴、資格、スキル、プロフィールを返す REST API（`/api/v1`）
- メールアドレスとパスワードによるユーザー登録・ログイン、JWT の発行と有効性確認
- Active Record による PostgreSQL のデータ管理とマイグレーション
- RSpec のリクエストテストと GitHub Actions による CI

フロントエンドの画面実装は別リポジトリです。全体のつながりは[システム構成図](docs/architecture.md)にまとめています。

## 技術スタック

| 領域 | 技術 |
| --- | --- |
| API | Ruby 3.4.13 / Rails 8.1.4.1（API モード） |
| データベース | PostgreSQL（Neon） |
| 認証 | bcrypt / JWT（HS256） |
| テスト・CI | RSpec / GitHub Actions |
| デプロイ | Docker / Render |
| フロントエンド | Next.js（[別リポジトリ](https://github.com/takoyan33/nextjs-portfolio)） |

## API の例

| メソッド | パス | 内容 |
| --- | --- | --- |
| `GET` | `/api/v1/portfolios` | 制作実績一覧 |
| `GET` | `/api/v1/portfolios/:id` | 制作実績の詳細 |
| `GET` | `/api/v1/histories` | 経歴一覧 |
| `POST` | `/api/v1/auth/register` | ユーザー登録（閉鎖済み・403） |
| `POST` | `/api/v1/auth/login` | ログイン・JWT 発行 |
| `GET` | `/api/v1/auth/validate` | JWT の有効性確認 |

全リソースの作成・更新（`POST` / `PATCH`）と `/api/v1/auth/validate` には `Authorization: Bearer <token>` が必要です。一覧・詳細（`GET`）は公開です。ユーザー登録（`/api/v1/auth/register`）は閉鎖しており 403 を返します。ログインには IP・email 単位のレート制限（rack-attack）があります。全エンドポイントの定義は [OpenAPI 仕様](swagger.yaml)を参照してください。

## 設計資料

| 資料 | 内容 |
| --- | --- |
| [システム構成図](docs/architecture.md) | フロントエンド、API、データベースの接続関係 |
| [ER 図](docs/er_diagram.md) | テーブルとカラムの構成 |
| [テーブル定義書](docs/table.md) | カラムの説明 |
| [認証設計書](docs/auth_design.md) | JWT の発行・検証と API の応答 |
| [API 設計ルール](docs/api.md) | エンドポイント設計の方針 |
| [認証 API 詳細](docs/api-detail.md/auth.md) | 登録・ログイン・検証 API の詳細 |
| [DB 設計ルール](docs/db.md) | PostgreSQL の設計方針 |

## ローカルでの確認

Ruby 3.4.13 と PostgreSQL を用意し、接続先を `DATABASE_URL` に設定します。JWT の署名には `JWT_SECRET_KEY` または Rails credentials の `jwt_secret_key` を使用します。

```bash
bundle install
bundle exec rails db:migrate
bundle exec rails server
```

```bash
RAILS_ENV=test bundle exec rails db:prepare
bundle exec rspec
```

テストには本番の Neon データベースではなく、独立したテスト用 PostgreSQL を指定してください。
