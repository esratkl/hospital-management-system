class UpdateUsersForBcrypt < ActiveRecord::Migration[8.1]
  def change
    # Rename encrypted_password to password_digest for has_secure_password
    rename_column :users, :encrypted_password, :password_digest
    
    # Remove Devise-specific columns
    remove_column :users, :reset_password_token, :string
    remove_column :users, :reset_password_sent_at, :datetime
    remove_column :users, :remember_created_at, :datetime
    remove_column :users, :jti, :string
    
    # Remove Devise indexes
    remove_index :users, :reset_password_token if index_exists?(:users, :reset_password_token)
    remove_index :users, :jti if index_exists?(:users, :jti)
  end
end
