# frozen_string_literal: true

require "rails_helper"

RSpec.describe Question, type: :model do
  describe "validations" do
    it { should validate_presence_of(:body) }
    it { should validate_presence_of(:question_type) }
    it { should define_enum_for(:question_type).with_values(%i[multiple_choice true_false text]) }
  end

  describe "associations" do
    it { should belong_to(:quiz) }
    it { should have_many(:choices).dependent(:destroy) }
  end

  describe "factory" do
    it "should create a valid question" do
      question = build(:question)
      expect(question).to be_valid
    end

    it "should not create a question without body" do
      question = build(:question, body: nil)
      expect(question).to_not be_valid
    end

    it "should not create a question without question_type" do
      question = build(:question, question_type: nil)
      expect(question).to_not be_valid
    end
  end
end
