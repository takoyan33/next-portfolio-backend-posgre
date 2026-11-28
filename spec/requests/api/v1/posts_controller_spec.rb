require 'rails_helper'

RSpec.describe 'Blog posts', type: :request do
  let!(:published_post) do
    Post.create!(title: '公開記事', slug: 'public-post', body_markdown: "### 見出し\n\n![画像](https://example.com/one.webp)", status: 'published')
  end
  let!(:draft_post) do
    Post.create!(title: '下書き', slug: 'draft-post', body_markdown: '非公開', status: 'draft')
  end

  it 'shows only published posts in the public index' do
    get '/api/v1/posts'
    expect(response).to have_http_status(:ok)
    data = JSON.parse(response.body).fetch('data')
    expect(data.map { |post| post.fetch('slug') }).to eq(['public-post'])
    expect(data.first).not_to have_key('body_markdown')
  end

  it 'returns the full Markdown body for a published post' do
    get '/api/v1/posts/public-post'
    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body).dig('data', 'body_markdown')).to include('![画像]')
  end

  it 'does not expose drafts through the public detail URL' do
    get '/api/v1/posts/draft-post'
    expect(response).to have_http_status(:not_found)
  end

  it 'rejects unauthenticated administration' do
    post '/api/v1/admin/posts', params: { post: { title: '不正', slug: 'unauthorized' } }
    expect(response).to have_http_status(:unauthorized)
    expect(Post.exists?(slug: 'unauthorized')).to be(false)
  end
end
