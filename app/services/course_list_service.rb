# frozen_string_literal: true

class CourseListService < ApplicationService
  def initialize(page, limit, query = nil, user_id = nil)
    @page = page
    @limit = limit
    @query = query
    @user_id = user_id
  end

  def call
    # Add progress information if user_id is provided
    if @user_id
      courses_with_progress = courses.map do |course|
        course.progress_percentage = CourseProgressService.call(course, @user_id)
        course
      end
      serialized_data = CourseSerializer.new(courses_with_progress).serializable_hash[:data]
    else
      serialized_data = CourseSerializer.new(courses).serializable_hash[:data]
    end

    ApiResponseService.success(serialized_data, meta)
  end

  def courses
    @courses ||= begin
      scope = Course
      scope = scope.where("title ILIKE ?", "%#{@query}%") if @query.present?
      scope.page(@page).per(@limit)
    end
  end

  def meta
    {
      current_page: courses.current_page,
      next_page: courses.next_page,
      prev_page: courses.prev_page,
      total_pages: courses.total_pages,
      total_count: courses.total_count
    }
  end
end
