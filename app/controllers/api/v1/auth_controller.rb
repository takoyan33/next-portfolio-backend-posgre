module Api
  module V1
    class AuthController < ApplicationController
      before_action :authenticate_request, only: [:validate]

      # API-001 POST /api/v1/auth/register
      # ユーザー登録は閉鎖した。書き込みAPIの認証を付けても、誰でも
      # アカウントを作れると意味がないため。管理者ユーザーは
      # Railsコンソール等で作成する（フロントエンドはこのAPIを使っていない）。
      def register
        render_error(message: 'Registration is disabled', status: :forbidden)
      end

      # API-002 POST /api/v1/auth/login
      # レート制限は config/initializers/rack_attack.rb（IP・email単位）。
      def login
        # emailでユーザーを検索（存在しない場合はnil）
        user = User.find_by(email: params[:email])

        # authenticate は has_secure_password によるメソッド
        # パスワードが一致すれば user を返し、不一致なら false
        if user&.authenticate(params[:password])
          render_auth_response(user, :ok)
        else
          # 認証失敗時：email or password が不正
          # セキュリティ上、どちらが間違っているかは明示しない
          render_error(message: 'Invalid email or password', status: :unauthorized)
        end
      end

      # API-003 GET /api/v1/auth/validate
      def validate
        render json: {
          message: 'Token is valid',
          user: {
            id: current_user.id,
            email: current_user.email
          }
        }, status: :ok
      end

      private

      def render_auth_response(user, status)
        # JWTトークンを生成（payloadにuser_idを含める）
        # encode_token は JWT.encode をラップしたメソッド
        token = encode_token({ user_id: user.id })

        # トークンとユーザー情報を返却
        # パスワードなどの機密情報は含めないように注意
        render json: {
          token: token,
          user: {
            id: user.id,
            email: user.email
          }
        }, status: status
      end
    end
  end
end
