class CreateLessons < ActiveRecord::Migration[7.1]
  def change
    create_table :lessons do |t|
      t.integer :course_module_id, null: false
      t.string :title, null: false
      t.text :content
      t.string :position, null: false
      t.integer :prerequisite_lesson_id

      t.timestamps
    end

    add_index :lessons, :course_module_id
    add_index :lessons, :prerequisite_lesson_id
  end
end
