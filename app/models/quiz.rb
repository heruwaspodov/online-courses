# frozen_string_literal: true

class Quiz < ApplicationRecord
  belongs_to :lesson
  has_many :questions, dependent: :destroy
  has_many :attempts, dependent: :destroy

  validates :pass_threshold, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
end
