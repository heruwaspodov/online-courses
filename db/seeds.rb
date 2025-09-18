# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Seeding database..."

# Create sample users
puts "Creating users..."
users = []
3.times do |i|
  user = User.find_or_create_by!(email: "user#{i+1}@example.com") do |u|
    u.first_name = "User"
    u.last_name = "#{i+1}"
  end
  users << user
end

# Create sample courses
puts "Creating courses..."
courses = []
2.times do |i|
  course = Course.find_or_create_by!(title: "Sample Course #{i+1}") do |c|
    c.description = "This is a sample course for demonstration purposes."
    c.capacity = 50
  end
  courses << course
end

# Create sample course modules
puts "Creating course modules..."
course_modules = []
courses.each_with_index do |course, course_index|
  2.times do |module_index|
    course_module = CourseModule.find_or_create_by!(course: course, position: module_index + 1) do |cm|
      cm.title = "Module #{module_index + 1} of Course #{course_index + 1}"
    end
    course_modules << course_module
  end
end

# Create sample lessons
puts "Creating lessons..."
lessons = []
course_modules.each_with_index do |course_module, module_index|
  3.times do |lesson_index|
    lesson = Lesson.find_or_create_by!(course_module: course_module, position: lesson_index + 1) do |l|
      l.title = "Lesson #{lesson_index + 1} in #{course_module.title}"
      l.content = "This is the content for lesson #{lesson_index + 1}."
    end
    lessons << lesson
  end
end

# Create sample enrollments
puts "Creating enrollments..."
enrollments = []
users.each_with_index do |user, user_index|
  courses.each_with_index do |course, course_index|
    # Only enroll users in some courses to have varied data
    if user_index != course_index
      enrollment = Enrollment.find_or_create_by!(user: user, course: course) do |e|
        e.status = [:enrolled, :in_progress, :completed].sample
      end
      enrollments << enrollment
    end
  end
end

# Create sample quizzes
puts "Creating quizzes..."
quizzes = []
lessons.first(4).each_with_index do |lesson, index|
  quiz = Quiz.find_or_create_by!(lesson: lesson) do |q|
    q.pass_threshold = [70, 80, 85, 90].sample
  end
  quizzes << quiz
end

# Create sample questions
puts "Creating questions..."
questions = []
quizzes.each_with_index do |quiz, quiz_index|
  3.times do |question_index|
    question = Question.find_or_create_by!(quiz: quiz, question_type: :multiple_choice) do |q|
      q.body = "What is the answer to question #{question_index + 1} in quiz #{quiz_index + 1}?"
    end
    questions << question
  end
  
  # Add one true/false question
  tf_question = Question.find_or_create_by!(quiz: quiz, question_type: :true_false) do |q|
    q.body = "Is this statement true or false in quiz #{quiz_index + 1}?"
  end
  questions << tf_question
end

# Create sample choices
puts "Creating choices..."
choices = []
questions.each_with_index do |question, question_index|
  if question.multiple_choice?
    4.times do |choice_index|
      choice = Choice.find_or_create_by!(question: question) do |c|
        c.text = "Choice #{choice_index + 1} for question #{question_index + 1}"
        c.correct = (choice_index == 0) # Make first choice correct
      end
      choices << choice
    end
  elsif question.true_false?
    # Create true/false choices
    true_choice = Choice.find_or_create_by!(question: question, text: "True") do |c|
      c.correct = true
    end
    false_choice = Choice.find_or_create_by!(question: question, text: "False") do |c|
      c.correct = false
    end
    choices << true_choice
    choices << false_choice
  end
end

# Create sample attempts
puts "Creating attempts..."
attempts = []
users.first(2).each_with_index do |user, user_index|
  quizzes.first(3).each_with_index do |quiz, quiz_index|
    # Only create attempts for some user-quiz combinations
    if user_index != quiz_index
      attempt = Attempt.find_or_create_by!(user: user, quiz: quiz) do |a|
        a.score_percent = [75.0, 82.5, 90.0, 95.5].sample
        a.passed = a.score_percent >= quiz.pass_threshold
        a.answers = { "question_1" => "answer_1", "question_2" => "answer_2" }
      end
      attempts << attempt
    end
  end
end

puts "Seeding completed successfully!"
puts "Created:"
puts "- #{users.length} users"
puts "- #{courses.length} courses"
puts "- #{course_modules.length} course modules"
puts "- #{lessons.length} lessons"
puts "- #{enrollments.length} enrollments"
puts "- #{quizzes.length} quizzes"
puts "- #{questions.length} questions"
puts "- #{choices.length} choices"
puts "- #{attempts.length} attempts"
