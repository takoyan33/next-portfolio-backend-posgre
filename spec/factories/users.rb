FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "admin#{n}@example.com" }
    # テスト高速化のため低コストの digest を直接設定する（パスワードは "password123"）
    password_digest { BCrypt::Password.create('password123', cost: BCrypt::Engine::MIN_COST) }
  end
end
