# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    first_name { "John" }
    last_name { "Doe" }
    password { "password123" }
  end

  factory :course do
    sequence(:title) { |n| "Course #{n}" }
    description { "A sample course" }
    capacity { 100 }
  end

  factory :course_module do
    course
    sequence(:title) { |n| "Module #{n}" }
    position { 1 }
  end

  factory :lesson do
    course_module
    sequence(:title) { |n| "Lesson #{n}" }
    content { "Lesson content" }
    position { "1" }
  end

  factory :enrollment do
    user
    course
    status { :enrolled }
  end

  factory :quiz do
    lesson
    pass_threshold { 70 }
  end

  factory :question do
    quiz
    body { "What is the answer?" }
    question_type { :multiple_choice }
  end

  factory :choice do
    question
    text { "Choice text" }
    correct { false }

    trait :correct do
      correct { true }
    end
  end

  factory :attempt do
    user
    quiz
    score_percent { 85.5 }
    passed { true }
    answers { {} }
  end
end
