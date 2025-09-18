# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::Auth", type: :request do
  let!(:user) { create(:user, email: "test@example.com", password: "password123") }

  describe "POST /api/auth/login" do
    context "with valid credentials" do
      it "returns an authentication token" do
        post "/api/auth/login", params: { email: "test@example.com", password: "password123" }

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        expect(json_response["data"]["token"]).to be_present
        expect(json_response["data"]["user"]).to be_present
        expect(json_response["data"]["user"]["email"]).to eq("test@example.com")
      end
    end

    context "with invalid credentials" do
      it "returns an error" do
        post "/api/auth/login", params: { email: "test@example.com", password: "wrongpassword" }

        expect(response).to have_http_status(:unauthorized)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
        expect(json_response["error"]["messages"]).to include("Invalid email or password")
      end
    end

    context "with missing parameters" do
      it "returns an error when email is missing" do
        post "/api/auth/login", params: { password: "password123" }

        expect(response).to have_http_status(:unauthorized)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
        expect(json_response["error"]["messages"]).to include("Invalid email or password")
      end

      it "returns an error when password is missing" do
        post "/api/auth/login", params: { email: "test@example.com" }

        expect(response).to have_http_status(:unauthorized)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
        expect(json_response["error"]["messages"]).to include("Invalid email or password")
      end
    end
  end

  describe "DELETE /api/auth/logout" do
    it "returns a success message" do
      delete "/api/auth/logout"

      expect(response).to have_http_status(:ok)
      json_response = response.parsed_body

      expect(json_response["data"]).to be_present
      expect(json_response["data"]["message"]).to eq("Logged out successfully")
    end
  end
end
