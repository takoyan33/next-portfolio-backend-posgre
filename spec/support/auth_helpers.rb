# リクエストスペック用の認証ヘルパー。
# ログインAPIを経由せず、アプリと同じ署名鍵で JWT を発行する。
module AuthHelpers
  def auth_headers(user)
    token = JWT.encode(
      { user_id: user.id, exp: 24.hours.from_now.to_i },
      Authenticable.jwt_secret,
      'HS256'
    )
    { 'Authorization' => "Bearer #{token}" }
  end
end
