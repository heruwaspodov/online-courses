# frozen_string_literal: true

require "rails_helper"

RSpec.describe Choice, type: :model do
  describe "validations" do
    it { should validate_presence_of(:text) }
  end

  describe "associations" do
    it { should belong_to(:question) }
  end

  describe "factory" do
    it "should create a valid choice" do
      choice = build(:choice)
      expect(choice).to be_valid
    end

    it "should not create a choice without text" do
      choice = build(:choice, text: nil)
      expect(choice).to_not be_valid
    end
  end
end
