# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::Users", type: :request do
  describe "POST /api/users" do
    context "with valid parameters" do
      it "creates a new user and returns a token" do
        user_params = {
          user: {
            email: "newuser@example.com",
            password: "password123",
            first_name: "New",
            last_name: "User"
          }
        }

        expect do
          post "/api/users", params: user_params
        end.to change(User, :count).by(1)

        expect(response).to have_http_status(:created)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        expect(json_response["data"]["token"]).to be_present
        expect(json_response["data"]["user"]).to be_present
        expect(json_response["data"]["user"]["email"]).to eq("newuser@example.com")
        expect(json_response["data"]["user"]["first_name"]).to eq("New")
        expect(json_response["data"]["user"]["last_name"]).to eq("User")
        expect(json_response["data"]["user"]["role"]).to eq("user")
      end
    end

    context "with invalid parameters" do
      it "returns an error when email is missing" do
        user_params = {
          user: {
            password: "password123",
            first_name: "New",
            last_name: "User"
          }
        }

        expect do
          post "/api/users", params: user_params
        end.to change(User, :count).by(0)

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end

      it "returns an error when password is missing" do
        user_params = {
          user: {
            email: "newuser@example.com",
            first_name: "New",
            last_name: "User"
          }
        }

        expect do
          post "/api/users", params: user_params
        end.to change(User, :count).by(0)

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end

      it "returns an error when password is too short" do
        user_params = {
          user: {
            email: "newuser@example.com",
            password: "123",
            first_name: "New",
            last_name: "User"
          }
        }

        expect do
          post "/api/users", params: user_params
        end.to change(User, :count).by(0)

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end
    end
  end
end
