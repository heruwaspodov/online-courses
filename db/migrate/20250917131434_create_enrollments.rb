class CreateEnrollments < ActiveRecord::Migration[7.1]
  def change
    create_table :enrollments do |t|
      t.integer :user_id, null: false
      t.integer :course_id, null: false
      t.integer :status, limit: 1

      t.timestamps
    end

    add_index :enrollments, :user_id
    add_index :enrollments, :course_id
    add_index :enrollments, [:user_id, :course_id], unique: true
  end
end
