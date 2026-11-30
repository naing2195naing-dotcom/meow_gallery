class ChangeUserIdTypeInSessions < ActiveRecord::Migration[8.1]
  def up
    return if column_exists?(:sessions, :user_id, :bigint)

    change_column :sessions, :user_id, :bigint, null: false
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
