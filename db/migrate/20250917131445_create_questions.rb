class CreateQuestions < ActiveRecord::Migration[7.1]
  def change
    create_table :questions do |t|
      t.integer :quiz_id, null: false
      t.text :body, null: false
      t.integer :question_type, limit: 1, null: false

      t.timestamps
    end

    add_index :questions, :quiz_id
  end
end
