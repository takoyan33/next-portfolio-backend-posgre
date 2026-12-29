FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "admin#{n}@example.com" }
    # User のバリデーション（新規作成時に password 必須・6文字以上）を満たすため
    # password_digest ではなく password を設定する。
    # bcrypt のコストは spec/rails_helper.rb でテスト用に下げている。
    password { 'password123' }
    password_confirmation { 'password123' }
  end
end
