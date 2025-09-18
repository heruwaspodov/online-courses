# frozen_string_literal: true

class Question < ApplicationRecord
  belongs_to :quiz
  has_many :choices, dependent: :destroy

  enum :question_type, { multiple_choice: 0, true_false: 1, text: 2 }

  validates :body, presence: true
  validates :question_type, presence: true
end
