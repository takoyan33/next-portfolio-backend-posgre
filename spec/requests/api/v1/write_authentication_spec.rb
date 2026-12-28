require 'rails_helper'

# 全リソースで「index / show は公開、create / update は JWT 認証必須」を確認する。
RSpec.describe 'Write authentication', type: :request do
  let(:user) { create(:user) }

  skill_params = { name: 'Ruby', rank: '★★★', tag: '経験年数：1年', about: '説明', icon: '/images/skill/ruby.svg' }

  resources = [
    { path: 'histories',    factory: :history,     key: :history,
      create: { title: '経歴', date: '2024年6月', body: '本文' },
      update: { title: '更新後' } },
    { path: 'jobs',         factory: :job,         key: :job,
      create: { title: '職歴', date: '2024年6月', body: '本文' },
      update: { title: '更新後' } },
    { path: 'licenses',     factory: :license,     key: :license,
      create: { title: '資格', date: '2024年6月' },
      update: { title: '更新後' } },
    { path: 'portfolios',   factory: :portfolio,   key: :portfolio,
      create: { name: '作品', date: '2024.4.12', tag: ['Rails'], topImg: '/images/top.png', time: '1ヶ月' },
      update: { name: '更新後' } },
    { path: 'front_skills', factory: :front_skill, key: :front_skill,
      create: skill_params, update: { name: '更新後' } },
    { path: 'back_skills',  factory: :back_skill,  key: :back_skill,
      create: skill_params, update: { name: '更新後' } },
    { path: 'infra_skills', factory: :infra_skill, key: :infra_skill,
      create: skill_params, update: { name: '更新後' } },
    { path: 'other_skills', factory: :other_skill, key: :other_skill,
      create: skill_params, update: { name: '更新後' } },
    { path: 'profiles',     factory: :profile,     key: :profile,
      create: { content: '本文', hobby: '音楽鑑賞', license: '資格' },
      update: { content: '更新後' } }
  ]

  resources.each do |resource|
    describe "/api/v1/#{resource[:path]}" do
      let!(:record) { create(resource[:factory]) }
      let(:model) { record.class }

      it 'allows public index' do
        get "/api/v1/#{resource[:path]}"
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['status']).to eq('SUCCESS')
      end

      it 'allows public show' do
        get "/api/v1/#{resource[:path]}/#{record.id}"
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['status']).to eq('SUCCESS')
      end

      it 'returns 401 ERROR format for unauthenticated create' do
        expect do
          post "/api/v1/#{resource[:path]}",
               params: { resource[:key] => resource[:create] }
        end.not_to change(model, :count)

        expect(response).to have_http_status(:unauthorized)
        expect(JSON.parse(response.body)['status']).to eq('ERROR')
      end

      it 'returns 401 ERROR format for unauthenticated update' do
        patch "/api/v1/#{resource[:path]}/#{record.id}",
              params: { resource[:key] => resource[:update] }

        expect(response).to have_http_status(:unauthorized)
        expect(JSON.parse(response.body)['status']).to eq('ERROR')
      end

      it 'creates with a valid Bearer token' do
        expect do
          post "/api/v1/#{resource[:path]}",
               params: { resource[:key] => resource[:create] },
               headers: auth_headers(user)
        end.to change(model, :count).by(1)

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['status']).to eq('SUCCESS')
      end

      it 'updates with a valid Bearer token' do
        patch "/api/v1/#{resource[:path]}/#{record.id}",
              params: { resource[:key] => resource[:update] },
              headers: auth_headers(user)

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['status']).to eq('SUCCESS')
      end
    end
  end
end
