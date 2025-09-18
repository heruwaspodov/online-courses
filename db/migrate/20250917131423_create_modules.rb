class CreateModules < ActiveRecord::Migration[7.1]
  def change
    create_table :course_modules do |t|
      t.integer :course_id, null: false
      t.string :title, null: false
      t.integer :position, null: false

      t.timestamps
    end

    add_index :course_modules, :course_id
  end
end
