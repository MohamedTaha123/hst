class AddUserIdToAnswers < ActiveRecord::Migration[8.0]
  def change
    add_reference :answers, :user, foreign_key: true, null: true
    
    execute <<-SQL
      UPDATE answers
      SET user_id = game_players.user_id
      FROM game_players
      WHERE answers.game_player_id = game_players.id
    SQL
    
    change_column_null :answers, :user_id, false
  end
end
