class CreateQuestions < ActiveRecord::Migration[8.0]
  def change
    create_table :questions do |t|
      t.references :game, null: false, foreign_key: true
      t.string :lyric_snippet
      t.json :choices
      t.integer :correct_index

      t.timestamps
    end
  end
end
