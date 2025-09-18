# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::Users", type: :request do
  describe "GET /api/profile" do
    let!(:user) { create(:user, email: "test@example.com", password: "password123") }

    context "with valid token" do
      it "returns the current user profile" do
        # First login to get a token
        post "/api/auth/login", params: { email: "test@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        # Now request the profile with the token
        get "/api/profile", headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        expect(json_response["data"]["email"]).to eq("test@example.com")
        expect(json_response["data"]["first_name"]).to eq(user.first_name)
        expect(json_response["data"]["last_name"]).to eq(user.last_name)
        expect(json_response["data"]["role"]).to eq("user")
      end
    end

    context "with invalid token" do
      it "returns an error" do
        get "/api/profile", headers: { "Authorization" => "Bearer invalid_token" }

        expect(response).to have_http_status(:unauthorized)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end
    end

    context "without token" do
      it "returns an error" do
        get "/api/profile"

        expect(response).to have_http_status(:unauthorized)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end
    end
  end
end
