class CreateAttempts < ActiveRecord::Migration[7.1]
  def change
    create_table :attempts do |t|
      t.integer :user_id, null: false
      t.integer :quiz_id, null: false
      t.float :score_percent
      t.boolean :passed
      t.jsonb :answers

      t.timestamps
    end

    add_index :attempts, :user_id
    add_index :attempts, :quiz_id
  end
end
