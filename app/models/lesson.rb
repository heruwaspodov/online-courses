# frozen_string_literal: true

class Lesson < ApplicationRecord
  belongs_to :course_module
  belongs_to :prerequisite_lesson, class_name: "Lesson", optional: true
  has_one :quiz, dependent: :destroy

  validates :title, presence: true
  validates :position, presence: true
end
