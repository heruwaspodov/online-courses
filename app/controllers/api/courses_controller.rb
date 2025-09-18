# frozen_string_literal: true

module Api
  class CoursesController < Api::BaseController
    include AdminAuthorization

    before_action :validate_pagination_params, only: [:index]
    before_action :set_course, only: %i[show update destroy]
    before_action :require_authentication!, except: %i[index show]
    before_action :authorize_admin!, only: %i[create update destroy]

    def index
      result = CourseListService.call(@page, @limit, params[:q], params[:user_id])
      render_success(result)
    end

    def show
      @course.progress_percentage = CourseProgressService.call(@course, params[:user_id]) if params[:user_id]

      serialized_course = CourseSerializer.new(@course).serializable_hash[:data]
      render_success({ data: serialized_course })
    end

    def create
      @course = Course.new(course_params)

      if @course.save
        serialized_course = CourseSerializer.new(@course).serializable_hash[:data]
        render_success({ data: serialized_course }, :created)
      else
        render_error(@course.errors.full_messages, :unprocessable_entity)
      end
    end

    def update
      if @course.update(course_params)
        serialized_course = CourseSerializer.new(@course).serializable_hash[:data]
        render_success({ data: serialized_course })
      else
        render_error(@course.errors.full_messages, :unprocessable_entity)
      end
    end

    def destroy
      @course.destroy
      render_success({ data: { message: "Course deleted successfully" } })
    end

    private

    def require_authentication!
      return if current_user

      render json: { error: "Unauthorized: Authentication required" }, status: :unauthorized
    end

    def validate_pagination_params
      validator = PageLimitValidator.new(params)
      render_error(validator.errors, :bad_request) unless validator.valid?

      @page = params[:page].to_i
      @limit = params[:limit].to_i
    end

    def set_course
      @course = Course.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      render_error(["Course not found"], :not_found)
    end

    def course_params
      params.require(:course).permit(:title, :description, :capacity)
    end
  end
end
