class CreateQuizzes < ActiveRecord::Migration[7.1]
  def change
    create_table :quizzes do |t|
      t.integer :lesson_id, null: false
      t.integer :pass_threshold, null: false

      t.timestamps
    end

    add_index :quizzes, :lesson_id
  end
end
