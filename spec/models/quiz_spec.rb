# frozen_string_literal: true

require "rails_helper"

# rubocop:disable Metrics/BlockLength
RSpec.describe Quiz, type: :model do
  describe "validations" do
    it { should validate_presence_of(:pass_threshold) }
    it { should validate_numericality_of(:pass_threshold).is_greater_than_or_equal_to(0).is_less_than_or_equal_to(100) }
  end

  describe "associations" do
    it { should belong_to(:lesson) }
    it { should have_many(:questions).dependent(:destroy) }
    it { should have_many(:attempts).dependent(:destroy) }
  end

  describe "factory" do
    it "should create a valid quiz" do
      quiz = build(:quiz)
      expect(quiz).to be_valid
    end

    it "should not create a quiz without pass_threshold" do
      quiz = build(:quiz, pass_threshold: nil)
      expect(quiz).to_not be_valid
    end

    it "should not create a quiz with negative pass_threshold" do
      quiz = build(:quiz, pass_threshold: -1)
      expect(quiz).to_not be_valid
    end

    it "should not create a quiz with pass_threshold over 100" do
      quiz = build(:quiz, pass_threshold: 101)
      expect(quiz).to_not be_valid
    end
  end
end
# rubocop:enable Metrics/BlockLength
