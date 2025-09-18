# frozen_string_literal: true

require "rails_helper"

RSpec.describe CourseModule, type: :model do
  describe "validations" do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:position) }
    it { should validate_numericality_of(:position).only_integer }
  end

  describe "associations" do
    it { should belong_to(:course) }
    it { should have_many(:lessons).dependent(:destroy) }
    it { should have_many(:quizzes).through(:lessons) }
  end

  describe "factory" do
    it "should create a valid course module" do
      course_module = build(:course_module)
      expect(course_module).to be_valid
    end

    it "should not create a course module without title" do
      course_module = build(:course_module, title: nil)
      expect(course_module).to_not be_valid
    end

    it "should not create a course module without position" do
      course_module = build(:course_module, position: nil)
      expect(course_module).to_not be_valid
    end
  end
end
