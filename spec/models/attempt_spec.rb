# frozen_string_literal: true

require "rails_helper"

RSpec.describe Attempt, type: :model do
  describe "validations" do
    it {
      should validate_numericality_of(:score_percent).is_greater_than_or_equal_to(0)
                                                     .is_less_than_or_equal_to(100)
                                                     .allow_nil
    }
  end

  describe "associations" do
    it { should belong_to(:user) }
    it { should belong_to(:quiz) }
  end

  describe "factory" do
    it "should create a valid attempt" do
      attempt = build(:attempt)
      expect(attempt).to be_valid
    end
  end
end
