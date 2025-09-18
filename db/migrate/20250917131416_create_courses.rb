class CreateCourses < ActiveRecord::Migration[7.1]
  def change
    create_table :courses do |t|
      t.string :title, null: false
      t.text :description
      t.integer :capacity

      t.timestamps
    end

    add_index :courses, :title, unique: true
  end
end
