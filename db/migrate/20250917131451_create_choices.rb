class CreateChoices < ActiveRecord::Migration[7.1]
  def change
    create_table :choices do |t|
      t.integer :question_id, null: false
      t.string :text, null: false
      t.boolean :correct, null: false

      t.timestamps
    end

    add_index :choices, :question_id
  end
end
