class CreateGames < ActiveRecord::Migration[8.0]
  def change
    create_table :games do |t|
      t.integer :mode
      t.integer :status
      t.integer :current_question

      t.timestamps
    end
  end
end
