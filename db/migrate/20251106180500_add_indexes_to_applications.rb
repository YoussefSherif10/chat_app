class AddIndexesToApplications < ActiveRecord::Migration[8.1]
  def change
    change_column_default :applications, :chats_count, from: nil, to: 0
    change_column_null :applications, :token, false
    add_index :applications, :token, unique: true
  end
end
