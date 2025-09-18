# frozen_string_literal: true

require "rails_helper"

RSpec.describe Enrollment, type: :model do
  describe "validations" do
    it { should validate_presence_of(:status) }
    it { should define_enum_for(:status).with_values(%i[enrolled in_progress completed]) }
  end

  describe "associations" do
    it { should belong_to(:user) }
    it { should belong_to(:course) }
  end

  describe "factory" do
    it "should create a valid enrollment" do
      enrollment = build(:enrollment, user: create(:user), course: create(:course))
      expect(enrollment).to be_valid
    end

    it "should not create an enrollment without status" do
      enrollment = build(:enrollment, status: nil)
      expect(enrollment).to_not be_valid
    end

    it "should not create duplicate enrollments for the same user and course" do
      user = create(:user)
      course = create(:course)
      create(:enrollment, user: user, course: course)
      enrollment = build(:enrollment, user: user, course: course)
      expect(enrollment).to_not be_valid
    end
  end
end
