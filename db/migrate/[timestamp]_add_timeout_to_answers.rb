class AddTimeoutToAnswers < ActiveRecord::Migration[8.0]
  def change
    add_column :answers, :timeout, :boolean, default: false, null: false
  end
end