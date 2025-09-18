# frozen_string_literal: true

class Enrollment < ApplicationRecord
  belongs_to :user
  belongs_to :course

  enum :status, { enrolled: 0, in_progress: 1, completed: 2 }

  validates :status, presence: true
  validates :user_id, uniqueness: { scope: :course_id }
end
