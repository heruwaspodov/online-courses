# frozen_string_literal: true

namespace :db do
  namespace :sample_data do
    desc "Reset and re-seed sample data"
    task reset: :environment do
      puts "Resetting sample data..."

      # Delete in reverse order of dependencies
      Attempt.delete_all
      Choice.delete_all
      Question.delete_all
      Quiz.delete_all
      Enrollment.delete_all
      Lesson.delete_all
      CourseModule.delete_all
      Course.delete_all
      User.delete_all

      puts "Sample data reset. Now re-seeding..."

      # Re-run the main seed file
      load(Rails.root.join("db/seeds.rb"))

      puts "Sample data reset and re-seeded successfully!"
    end
  end
end
