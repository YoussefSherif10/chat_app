class DefaultChatsCountZero < ActiveRecord::Migration[8.1]
  def up
    # Backfill NULLs to zero
    execute "UPDATE applications SET chats_count = 0 WHERE chats_count IS NULL"
    change_column_default :applications, :chats_count, 0
    change_column_null :applications, :chats_count, false
  end

  def down
    change_column_null :applications, :chats_count, true
    change_column_default :applications, :chats_count, nil
  end
end
