# frozen_string_literal: true

class CourseModule < ApplicationRecord
  belongs_to :course
  has_many :lessons, dependent: :destroy
  has_many :quizzes, through: :lessons

  validates :title, presence: true
  validates :position, presence: true, numericality: { only_integer: true }
end
