# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::Courses Authorization", type: :request do
  let!(:admin_user) { create(:user, email: "admin@example.com", password: "password123", role: :admin) }
  let!(:regular_user) { create(:user, email: "user@example.com", password: "password123", role: :user) }
  let!(:course) { create(:course, title: "Test Course", description: "A test course", capacity: 50) }

  describe "POST /api/courses" do
    context "when user is not authenticated" do
      it "returns 401 unauthorized" do
        post "/api/courses", params: { course: { title: "New Course", description: "A new course", capacity: 30 } }

        expect(response).to have_http_status(:unauthorized)
        json_response = response.parsed_body
        expect(json_response["error"]).to eq("Unauthorized: Authentication required")
      end
    end

    context "when user is authenticated but not admin" do
      it "returns 403 forbidden" do
        # Login as regular user
        post "/api/auth/login", params: { email: "user@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        # Try to create course
        post "/api/courses",
             params: { course: { title: "New Course", description: "A new course", capacity: 30 } },
             headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:forbidden)
        json_response = response.parsed_body
        expect(json_response["error"]).to eq("Forbidden: Admin access required")
      end
    end

    context "when user is admin" do
      it "allows course creation" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        # Create course
        expect do
          post "/api/courses",
               params: { course: { title: "New Course", description: "A new course", capacity: 30 } },
               headers: { "Authorization" => "Bearer #{token}" }
        end.to change(Course, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end
  end

  describe "PATCH /api/courses/:id" do
    context "when user is not authenticated" do
      it "returns 401 unauthorized" do
        patch "/api/courses/#{course.id}", params: { course: { title: "Updated Course" } }

        expect(response).to have_http_status(:unauthorized)
        json_response = response.parsed_body
        expect(json_response["error"]).to eq("Unauthorized: Authentication required")
      end
    end

    context "when user is authenticated but not admin" do
      it "returns 403 forbidden" do
        # Login as regular user
        post "/api/auth/login", params: { email: "user@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        # Try to update course
        patch "/api/courses/#{course.id}",
              params: { course: { title: "Updated Course" } },
              headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:forbidden)
        json_response = response.parsed_body
        expect(json_response["error"]).to eq("Forbidden: Admin access required")
      end
    end

    context "when user is admin" do
      it "allows course update" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        # Update course
        patch "/api/courses/#{course.id}",
              params: { course: { title: "Updated Course" } },
              headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:ok)
        course.reload
        expect(course.title).to eq("Updated Course")
      end
    end
  end

  describe "DELETE /api/courses/:id" do
    context "when user is not authenticated" do
      it "returns 401 unauthorized" do
        delete "/api/courses/#{course.id}"

        expect(response).to have_http_status(:unauthorized)
        json_response = response.parsed_body
        expect(json_response["error"]).to eq("Unauthorized: Authentication required")
      end
    end

    context "when user is authenticated but not admin" do
      it "returns 403 forbidden" do
        # Login as regular user
        post "/api/auth/login", params: { email: "user@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        # Try to delete course
        delete "/api/courses/#{course.id}", headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:forbidden)
        json_response = response.parsed_body
        expect(json_response["error"]).to eq("Forbidden: Admin access required")
      end
    end

    context "when user is admin" do
      it "allows course deletion" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        # Delete course
        expect do
          delete "/api/courses/#{course.id}", headers: { "Authorization" => "Bearer #{token}" }
        end.to change(Course, :count).by(-1)

        expect(response).to have_http_status(:ok)
      end
    end
  end
end
