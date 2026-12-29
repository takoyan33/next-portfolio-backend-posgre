require 'rails_helper'

RSpec.describe 'Api::V1::Auth', type: :request do
  let!(:user) { create(:user, email: 'admin@example.com') }

  before do
    # レート制限のカウントはプロセス内メモリに残るため、例ごとに初期化する
    Rack::Attack.cache.store.clear
  end

  describe 'POST /api/v1/auth/register' do
    it 'is closed and returns 403 without creating a user' do
      expect do
        post '/api/v1/auth/register',
             params: { email: 'new@example.com', password: 'password123' },
             as: :json
      end.not_to change(User, :count)

      expect(response).to have_http_status(:forbidden)
      json = JSON.parse(response.body)
      expect(json['status']).to eq('ERROR')
      expect(json['message']).to be_present
    end
  end

  describe 'POST /api/v1/auth/login' do
    it 'returns a JWT token with valid credentials' do
      post '/api/v1/auth/login',
           params: { email: 'admin@example.com', password: 'password123' },
           as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['token']).to be_present
      expect(json.dig('user', 'email')).to eq('admin@example.com')
    end

    it 'returns 401 ERROR format with a wrong password' do
      post '/api/v1/auth/login',
           params: { email: 'admin@example.com', password: 'wrong-password' },
           as: :json

      expect(response).to have_http_status(:unauthorized)
      json = JSON.parse(response.body)
      expect(json['status']).to eq('ERROR')
      expect(json['message']).to eq('Invalid email or password')
    end

    it 'throttles repeated login attempts for the same email with 429' do
      10.times do
        post '/api/v1/auth/login',
             params: { email: 'admin@example.com', password: 'wrong-password' },
             as: :json
        expect(response).to have_http_status(:unauthorized)
      end

      post '/api/v1/auth/login',
           params: { email: 'admin@example.com', password: 'wrong-password' },
           as: :json

      expect(response).to have_http_status(:too_many_requests)
      expect(response.headers['Retry-After']).to be_present
      expect(JSON.parse(response.body)['status']).to eq('ERROR')

      # 制限は email 単位のため、別アカウントの試行はまだ通る（401）
      post '/api/v1/auth/login',
           params: { email: 'other@example.com', password: 'wrong-password' },
           as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe 'GET /api/v1/auth/validate' do
    it 'returns 200 with a valid Bearer token' do
      get '/api/v1/auth/validate', headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).dig('user', 'email')).to eq('admin@example.com')
    end

    it 'returns 401 ERROR format without a token' do
      get '/api/v1/auth/validate'

      expect(response).to have_http_status(:unauthorized)
      expect(JSON.parse(response.body)['status']).to eq('ERROR')
    end

    it 'returns 401 with an invalid token' do
      get '/api/v1/auth/validate', headers: { 'Authorization' => 'Bearer invalid-token' }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
