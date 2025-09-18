# frozen_string_literal: true

class Course < ApplicationRecord
  has_many :course_modules, dependent: :destroy
  has_many :enrollments, dependent: :destroy
  has_many :users, through: :enrollments

  validates :title, presence: true, uniqueness: true
  validates :capacity, presence: true, numericality: { greater_than: 0 }

  attr_accessor :progress_percentage
end
