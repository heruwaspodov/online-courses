# frozen_string_literal: true

class CourseProgressService < ApplicationService
  def initialize(course, user_id)
    @course = course
    @user_id = user_id
  end

  def call
    calculate_progress
  end

  private

  def calculate_progress
    # Eager load associations to prevent N+1 queries
    course_with_modules = Course.includes(course_modules: { lessons: [:quiz] })
                                .find(@course.id)

    # Get total lessons in the course
    total_lessons = course_with_modules.course_modules
                                       .flat_map(&:lessons)
                                       .count

    return 0 if total_lessons.zero?

    # Get completed lessons by the user
    completed_lessons = count_completed_lessons(course_with_modules)

    # Calculate percentage
    ((completed_lessons.to_f / total_lessons) * 100).round(2)
  end

  def count_completed_lessons(course_with_modules)
    completed_count = 0

    course_with_modules.course_modules.each do |course_module|
      course_module.lessons.each do |lesson|
        # Lessons without quizzes are automatically completed
        if lesson.quiz.nil?
          completed_count += 1
        else
          # Check if user has passed the quiz
          passed_attempt = lesson.quiz.attempts
                                 .exists?(user_id: @user_id, passed: true)
          completed_count += 1 if passed_attempt
        end
      end
    end

    completed_count
  end
end
