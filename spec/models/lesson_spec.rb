# frozen_string_literal: true

require "rails_helper"

RSpec.describe Lesson, type: :model do
  describe "validations" do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:position) }
  end

  describe "associations" do
    it { should belong_to(:course_module) }
    it { should belong_to(:prerequisite_lesson).class_name("Lesson").optional }
    it { should have_one(:quiz).dependent(:destroy) }
  end

  describe "factory" do
    it "should create a valid lesson" do
      lesson = build(:lesson)
      expect(lesson).to be_valid
    end

    it "should not create a lesson without title" do
      lesson = build(:lesson, title: nil)
      expect(lesson).to_not be_valid
    end

    it "should not create a lesson without position" do
      lesson = build(:lesson, position: nil)
      expect(lesson).to_not be_valid
    end
  end
end
