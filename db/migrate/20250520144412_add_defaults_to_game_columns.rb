class AddDefaultsToGameColumns < ActiveRecord::Migration[8.0]
  def change
    change_column_default :games, :mode, from: nil, to: 0
    change_column_default :games, :status, from: nil, to: 0
  end
end
