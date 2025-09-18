# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::Courses", type: :request do
  let!(:admin_user) { create(:user, email: "admin@example.com", password: "password123", role: :admin) }
  let!(:user) { create(:user) }
  let!(:course1) { create(:course, title: "Course 1", description: "Description for course 1", capacity: 50) }
  let!(:course2) { create(:course, title: "Course 2", description: "Description for course 2", capacity: 50) }
  let!(:course3) { create(:course, title: "Course 3", description: "Description for course 3", capacity: 50) }
  let!(:special_course) do
    create(:course, title: "Special Course", description: "A special course for testing", capacity: 30)
  end

  # Create course modules and lessons for progress testing
  let!(:course_module1) { create(:course_module, course: course1, title: "Module 1", position: 1) }
  let!(:lesson1) do
    create(:lesson, course_module: course_module1, title: "Lesson 1", content: "Content 1", position: "1")
  end
  let!(:lesson2) do
    create(:lesson, course_module: course_module1, title: "Lesson 2", content: "Content 2", position: "2")
  end
  let!(:quiz1) { create(:quiz, lesson: lesson1, pass_threshold: 70) }
  let!(:quiz2) { create(:quiz, lesson: lesson2, pass_threshold: 70) }

  describe "GET /api/courses" do
    context "with valid pagination params" do
      it "returns a list of courses" do
        get "/api/courses", params: { page: 1, limit: 3 }

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        expect(json_response["data"].length).to eq(3)
        expect(json_response["meta"]).to be_present
        expect(json_response["meta"]["current_page"]).to eq(1)
        expect(json_response["meta"]["total_pages"]).to eq(2)
        expect(json_response["meta"]["total_count"]).to eq(4)
      end
    end

    context "with search query" do
      it "returns courses matching the search query" do
        get "/api/courses", params: { page: 1, limit: 10, q: "Special" }

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        expect(json_response["data"].length).to eq(1)
        expect(json_response["data"][0]["attributes"]["title"]).to eq("Special Course")
        expect(json_response["meta"]).to be_present
        expect(json_response["meta"]["total_count"]).to eq(1)
      end

      it "returns empty results when no courses match the search query" do
        get "/api/courses", params: { page: 1, limit: 10, q: "Nonexistent" }

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_an(Array)
        expect(json_response["data"].length).to eq(0)
        expect(json_response["meta"]).to be_present
        expect(json_response["meta"]["total_count"]).to eq(0)
      end
    end

    context "with user_id parameter" do
      it "returns courses with progress percentage" do
        # Create an attempt for one lesson
        create(:attempt, user: user, quiz: quiz1, score_percent: 80.0, passed: true)

        get "/api/courses", params: { page: 1, limit: 10, user_id: user.id }

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        # Find course1 in the response
        course1_data = json_response["data"].find { |c| c["attributes"]["title"] == "Course 1" }
        expect(course1_data).to be_present
        expect(course1_data["attributes"]["progress_percentage"]).to eq(50.0) # 1 out of 2 lessons completed
      end

      it "returns 0 progress percentage when user_id is invalid" do
        get "/api/courses", params: { page: 1, limit: 10, user_id: 999_999 }

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        course1_data = json_response["data"].find { |c| c["attributes"]["title"] == "Course 1" }
        expect(course1_data["attributes"]["progress_percentage"]).to eq(0) # No progress for invalid user
      end
    end

    context "without required params" do
      it "returns an error when page is missing" do
        get "/api/courses", params: { limit: 3 }

        expect(response).to have_http_status(:bad_request)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end

      it "returns an error when limit is missing" do
        get "/api/courses", params: { page: 1 }

        expect(response).to have_http_status(:bad_request)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end
    end

    context "with invalid params" do
      it "returns an error when page is not a positive integer" do
        get "/api/courses", params: { page: 0, limit: 3 }

        expect(response).to have_http_status(:bad_request)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end

      it "returns an error when limit is not a positive integer" do
        get "/api/courses", params: { page: 1, limit: 0 }

        expect(response).to have_http_status(:bad_request)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end

      it "returns an error when limit exceeds 100" do
        get "/api/courses", params: { page: 1, limit: 150 }

        expect(response).to have_http_status(:bad_request)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end
    end
  end

  describe "GET /api/courses/:id" do
    context "when course exists" do
      it "returns the course details" do
        get "/api/courses/#{course1.id}"

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        expect(json_response["data"]["attributes"]["title"]).to eq("Course 1")
        expect(json_response["data"]["attributes"]["description"]).to eq("Description for course 1")
        expect(json_response["data"]["attributes"]["capacity"]).to eq(50)
      end

      it "returns the course with progress when user_id is provided" do
        # Create an attempt for one lesson
        create(:attempt, user: user, quiz: quiz1, score_percent: 80.0, passed: true)

        get "/api/courses/#{course1.id}", params: { user_id: user.id }

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        expect(json_response["data"]["attributes"]["title"]).to eq("Course 1")
        expect(json_response["data"]["attributes"]["progress_percentage"]).to eq(50.0) # 1 out of 2 lessons completed
      end
    end

    context "when course does not exist" do
      it "returns a 404 error" do
        get "/api/courses/999999"

        expect(response).to have_http_status(:not_found)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
        expect(json_response["error"]["messages"]).to include("Course not found")
      end
    end
  end

  describe "POST /api/courses" do
    context "with valid parameters" do
      it "creates a new course" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        course_params = {
          course: {
            title: "New Course",
            description: "A new course",
            capacity: 100
          }
        }

        expect do
          post "/api/courses", params: course_params, headers: { "Authorization" => "Bearer #{token}" }
        end.to change(Course, :count).by(1)

        expect(response).to have_http_status(:created)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        expect(json_response["data"]["attributes"]["title"]).to eq("New Course")
        expect(json_response["data"]["attributes"]["description"]).to eq("A new course")
        expect(json_response["data"]["attributes"]["capacity"]).to eq(100)
      end
    end

    context "with invalid parameters" do
      it "returns an error when title is missing" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        course_params = {
          course: {
            description: "A new course",
            capacity: 100
          }
        }

        expect do
          post "/api/courses", params: course_params, headers: { "Authorization" => "Bearer #{token}" }
        end.to change(Course, :count).by(0)

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end

      it "returns an error when capacity is missing" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        course_params = {
          course: {
            title: "New Course",
            description: "A new course"
          }
        }

        expect do
          post "/api/courses", params: course_params, headers: { "Authorization" => "Bearer #{token}" }
        end.to change(Course, :count).by(0)

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
      end
    end
  end

  describe "PATCH /api/courses/:id" do
    context "when course exists" do
      it "updates the course" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        course_params = {
          course: {
            title: "Updated Course",
            description: "An updated course",
            capacity: 75
          }
        }

        patch "/api/courses/#{course1.id}", params: course_params, headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        expect(json_response["data"]["attributes"]["title"]).to eq("Updated Course")
        expect(json_response["data"]["attributes"]["description"]).to eq("An updated course")
        expect(json_response["data"]["attributes"]["capacity"]).to eq(75)

        course1.reload
        expect(course1.title).to eq("Updated Course")
        expect(course1.description).to eq("An updated course")
        expect(course1.capacity).to eq(75)
      end
    end

    context "when course does not exist" do
      it "returns a 404 error" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        course_params = {
          course: {
            title: "Updated Course",
            description: "An updated course",
            capacity: 75
          }
        }

        patch "/api/courses/999999", params: course_params, headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:not_found)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
        expect(json_response["error"]["messages"]).to include("Course not found")
      end
    end

    context "with invalid parameters" do
      it "returns an error when title is blank" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        course_params = {
          course: {
            title: "",
            description: "An updated course",
            capacity: 75
          }
        }

        patch "/api/courses/#{course1.id}", params: course_params, headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present

        course1.reload
        expect(course1.title).not_to eq("")
      end
    end
  end

  describe "DELETE /api/courses/:id" do
    context "when course exists" do
      it "deletes the course" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        expect do
          delete "/api/courses/#{course2.id}", headers: { "Authorization" => "Bearer #{token}" }
        end.to change(Course, :count).by(-1)

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body

        expect(json_response["data"]).to be_present
        expect(json_response["data"]["message"]).to eq("Course deleted successfully")
      end
    end

    context "when course does not exist" do
      it "returns a 404 error" do
        # Login as admin
        post "/api/auth/login", params: { email: "admin@example.com", password: "password123" }
        json_response = response.parsed_body
        token = json_response["data"]["token"]

        delete "/api/courses/999999", headers: { "Authorization" => "Bearer #{token}" }

        expect(response).to have_http_status(:not_found)
        json_response = response.parsed_body

        expect(json_response["error"]).to be_present
        expect(json_response["error"]["messages"]).to include("Course not found")
      end
    end
  end
end
