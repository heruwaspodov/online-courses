class AddPasswordDigestAndRoleToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :password_digest, :string
    add_column :users, :role, :integer, default: 0
  end
end
