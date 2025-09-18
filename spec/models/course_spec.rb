# frozen_string_literal: true

require "rails_helper"

# rubocop:disable Metrics/BlockLength
RSpec.describe Course, type: :model do
  describe "validations" do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:capacity) }
    it { should validate_numericality_of(:capacity).is_greater_than(0) }
  end

  describe "associations" do
    it { should have_many(:course_modules).dependent(:destroy) }
    it { should have_many(:enrollments).dependent(:destroy) }
    it { should have_many(:users).through(:enrollments) }
  end

  describe "factory" do
    it "should create a valid course" do
      course = build(:course, title: "Test Course")
      expect(course).to be_valid
    end

    it "should not create a course without title" do
      course = build(:course, title: nil)
      expect(course).to_not be_valid
    end

    it "should not create a course without capacity" do
      course = build(:course, capacity: nil)
      expect(course).to_not be_valid
    end

    it "should not create a course with negative capacity" do
      course = build(:course, capacity: -1)
      expect(course).to_not be_valid
    end

    it "should not create duplicate courses with the same title" do
      create(:course, title: "Test Course")
      course = build(:course, title: "Test Course")
      expect(course).to_not be_valid
    end
  end
end
# rubocop:enable Metrics/BlockLength
