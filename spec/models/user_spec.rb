# frozen_string_literal: true

require "rails_helper"

# rubocop:disable Metrics/BlockLength
RSpec.describe User, type: :model do
  describe "validations" do
    it { should validate_presence_of(:email) }
    it { should validate_presence_of(:first_name) }
    it { should validate_length_of(:first_name).is_at_most(100) }
    it { should validate_presence_of(:last_name) }
    it { should validate_length_of(:last_name).is_at_most(100) }
  end

  describe "associations" do
    it { should have_many(:enrollments).dependent(:destroy) }
    it { should have_many(:courses).through(:enrollments) }
    it { should have_many(:attempts).dependent(:destroy) }
  end

  describe "factory" do
    it "should create a valid user" do
      user = build(:user, email: "test@example.com")
      expect(user).to be_valid
    end

    it "should not create a user without email" do
      user = build(:user, email: nil)
      expect(user).to_not be_valid
    end

    it "should not create a user without first_name" do
      user = build(:user, first_name: nil)
      expect(user).to_not be_valid
    end

    it "should not create a user without last_name" do
      user = build(:user, last_name: nil)
      expect(user).to_not be_valid
    end

    it "should not create duplicate users with the same email" do
      create(:user, email: "test@example.com")
      user = build(:user, email: "test@example.com")
      expect(user).to_not be_valid
    end
  end
end
# rubocop:enable Metrics/BlockLength
