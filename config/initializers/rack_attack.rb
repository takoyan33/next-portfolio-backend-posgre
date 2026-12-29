# ログイン試行のレート制限（パスワード総当たり対策）。
#
# - email 単位: 同一アカウントへの試行を 5 分間に 10 回まで
# - IP 単位:    同一 IP からの試行を 5 分間に 30 回まで
#   （ログインはフロントエンドの BFF 経由でも届くため、IP は共有されうる。
#     主たる制限は email 単位で、IP 単位は緩めに設定している）
#
# カウントはプロセス内メモリに保持する。Render の単一インスタンス構成を
# 前提としており、複数インスタンス化する場合は Redis 等の共有ストアへ
# 移行すること。テスト環境の cache_store は :null_store のため、
# Rails.cache ではなく専用の MemoryStore を明示している。
class Rack::Attack
  self.cache.store = ActiveSupport::Cache::MemoryStore.new

  LOGIN_PATH = '/api/v1/auth/login'

  def self.login_request?(request)
    request.post? && request.path == LOGIN_PATH
  end

  def self.login_email(request)
    email = request.params['email']
    if email.blank? && request.content_type.to_s.include?('json')
      body = request.body&.read
      request.body&.rewind
      email = begin
        JSON.parse(body.to_s)['email']
      rescue JSON::ParserError
        nil
      end
    end
    email.to_s.strip.downcase.presence
  end

  throttle('login/email', limit: 10, period: 5.minutes) do |request|
    login_email(request) if login_request?(request)
  end

  throttle('login/ip', limit: 30, period: 5.minutes) do |request|
    if login_request?(request)
      request.env['action_dispatch.remote_ip']&.to_s.presence || request.ip
    end
  end

  self.throttled_responder = lambda do |request|
    match_data = request.env['rack.attack.match_data'] || {}
    period = match_data[:period].to_i
    retry_after = period.positive? ? period - (Time.now.to_i % period) : 60

    [
      429,
      {
        'Content-Type' => 'application/json',
        'Retry-After' => retry_after.to_s
      },
      [JSON.generate(
        status: 'ERROR',
        message: 'Too many login attempts. Please try again later.',
        errors: []
      )]
    ]
  end
end
