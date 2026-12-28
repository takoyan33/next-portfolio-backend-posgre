require 'rails_helper'

RSpec.describe "Api::V1::Portfolios", type: :request do
  let!(:portfolio) { create(:portfolio) }
  let(:user) { create(:user) }

  describe "GET /api/v1/portfolios" do
    it "returns a list of portfolios" do
      get "/api/v1/portfolios"
      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(JSON.parse(response.body)['data'].size).to eq(1)
    end
  end

  describe "GET /api/v1/portfolios/:id" do
    it "returns the portfolio" do
      get "/api/v1/portfolios/#{portfolio.id}"
      # puts response.body

      expect(response).to have_http_status(:success)

      json = JSON.parse(response.body)
      expect(json["data"]["id"]).to eq(portfolio.id) 
      expect(json["data"]["name"]).to eq(portfolio.name)
    end
  end

  describe "PUT /api/v1/portfolios/:id" do
    it "updates the Markdown body" do
      body_markdown = "### タイトル\n\n画像埋め込み\n\n![画面](https://example.com/image.webp)"

      put "/api/v1/portfolios/#{portfolio.id}",
          params: { portfolio: { body_markdown: body_markdown } },
          headers: auth_headers(user)

      expect(response).to have_http_status(:success)
      expect(portfolio.reload.body_markdown).to eq(body_markdown)
      expect(JSON.parse(response.body).dig("data", "body_markdown")).to eq(body_markdown)
    end

    it "rejects a Markdown body longer than the limit with 422 ERROR format" do
      put "/api/v1/portfolios/#{portfolio.id}",
          params: { portfolio: { body_markdown: "a" * 100_001 } },
          headers: auth_headers(user)

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("ERROR")
      expect(json["message"]).to be_present
      expect(json.dig("errors", "body_markdown")).to be_present
      expect(portfolio.reload.body_markdown).to be_nil
    end

    it "returns 401 without a token" do
      put "/api/v1/portfolios/#{portfolio.id}",
          params: { portfolio: { body_markdown: "x" } }

      expect(response).to have_http_status(:unauthorized)
      expect(JSON.parse(response.body)["status"]).to eq("ERROR")
      expect(portfolio.reload.body_markdown).to be_nil
    end
  end

  describe "POST /api/v1/portfolios" do
    it "returns 422 ERROR format when validation fails" do
      expect {
        post "/api/v1/portfolios",
             params: { portfolio: { name: "x", body_markdown: "a" * 100_001 } },
             headers: auth_headers(user)
      }.not_to change(Portfolio, :count)

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("ERROR")
      expect(json.dig("errors", "body_markdown")).to be_present
    end

    it "returns 401 without a token" do
      expect {
        post "/api/v1/portfolios", params: { portfolio: { name: "x" } }
      }.not_to change(Portfolio, :count)

      expect(response).to have_http_status(:unauthorized)
    end
  end

  # describe "POST /api/v1/portfolios" do
  #   context "with valid parameters" do
  #     let(:valid_attributes) { 
  #       { 
  #         name: "Test Portfolio",
  #         date: "2024-03-18",
  #         tag: ["Test"],
  #         about: "Test about",
  #         function: "Test function",
  #         appeal: "Test appeal",
  #         time: "1ヶ月",
  #         front_skill: ["Test"],
  #         back_skill: ["Test"],
  #         infra_skill: ["Test"]
  #       }
  #     }

  #     it "creates a new portfolio" do
  #       expect {
  #         post "/api/v1/portfolios", params: { portfolio: valid_attributes }
  #       }.to change(Portfolio, :count).by(1)
  #       expect(response).to have_http_status(:success)
  #     end
  #   end
  # end

  # describe "PUT /api/v1/portfolios/:id" do
  #   context "with invalid parameters" do
  #     it "returns a 422 Unprocessable Entity status and error message" do
  #       put "/api/v1/portfolios/#{portfolio.id}", params: { portfolio: { name: "" } }
  #       expect(response).to have_http_status(:success)
  #       json = JSON.parse(response.body)
  #     end
  #   end
  # end

  # describe "DELETE /api/v1/portfolios/:id" do
  #   it "deletes the portfolio" do
  #     expect {
  #       delete "/api/v1/portfolios/#{portfolio.id}"
  #     }.to change(Portfolio, :count).by(-1)
  #     expect(response).to have_http_status(:success)
  #   end
  # end
end
