# frozen_string_literal: true

class CourseSerializer
  include JSONAPI::Serializer

  attributes :id, :title, :description, :capacity, :created_at, :updated_at, :progress_percentage

  attribute :progress_percentage do |object|
    object.progress_percentage || 0
  end
end
