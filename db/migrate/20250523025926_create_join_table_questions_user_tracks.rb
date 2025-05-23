class CreateJoinTableQuestionsUserTracks < ActiveRecord::Migration[8.0]
  def change
    create_join_table :questions, :user_tracks do |t|
      # t.index [:question_id, :user_track_id]
      # t.index [:user_track_id, :question_id]
    end
  end
end
