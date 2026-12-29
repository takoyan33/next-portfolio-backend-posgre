module Authenticable
  extend ActiveSupport::Concern

  # JWT の署名鍵。環境変数を優先し、なければ Rails credentials を使う。
  # テスト環境でのみ、どちらも未設定の場合にテスト専用の鍵へフォールバックする
  # （本番・開発で鍵が未設定のまま空鍵で署名／検証されることを防ぐ）。
  def self.jwt_secret
    secret = ENV['JWT_SECRET_KEY'].presence
    secret ||= begin
      Rails.application.credentials.jwt_secret_key
    rescue StandardError
      nil
    end
    secret = 'test-only-jwt-secret' if secret.blank? && Rails.env.test?
    secret
  end

  # Authorization: Bearer <JWT> ヘッダーを検証し、@current_user を設定する。
  # 検証できない場合は 401 を返してアクションを実行しない。
  def authenticate_request
    payload = decode_token(bearer_token)
    @current_user = User.find_by(id: payload['user_id']) if payload
    return if @current_user

    render json: { status: 'ERROR', message: 'Not Authorized', errors: [] },
           status: :unauthorized
  rescue JWT::DecodeError, ActiveRecord::RecordNotFound
    render json: { status: 'ERROR', message: 'Not Authorized', errors: [] },
           status: :unauthorized
  end

  def current_user
    @current_user
  end

  private

  def bearer_token
    header = request.headers['Authorization'].to_s
    match = header.match(/\ABearer\s+(.+)\z/i)
    match && match[1].strip
  end

  def encode_token(payload, exp = 24.hours.from_now)
    secret = Authenticable.jwt_secret
    raise 'JWT_SECRET_KEY is not configured' if secret.blank?

    payload[:exp] = exp.to_i
    JWT.encode(payload, secret, 'HS256')
  end

  def decode_token(token)
    return nil if token.blank?

    secret = Authenticable.jwt_secret
    return nil if secret.blank?

    decoded = JWT.decode(token, secret, true, algorithm: 'HS256')
    decoded[0]
  end
end
