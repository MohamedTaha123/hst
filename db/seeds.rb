
# Create sample games with different modes and statuses
solo_game = Game.create!(mode: :solo_mode, status: :game_finished, current_question: 3)




# Seed 50 questions
50.times do
  lyric = [
    "Is this the real life? Is this just fantasy?",
    "I got a feeling that tonight's gonna be a good night",
    "Cause baby you're a firework",
    "Hello from the other side",
    "I'm gonna take my horse to the old town road",
    "I see a little silhouetto of a man",
    "We will, we will rock you",
    "Let it go, let it go, can't hold it back anymore",
    "Just a small town girl, living in a lonely world",
    "Billie Jean is not my lover",
    "I came in like a wrecking ball",
    "Shake it off, shake it off",
    "I want it that way",
    "It's a beautiful day, don't let it get away",
    "Oops, I did it again",
    "You are the dancing queen",
    "I kissed a girl and I liked it",
    "You can't always get what you want",
    "We're no strangers to love",
    "I’m in love with the shape of you"
  ].sample + " (#{rand(1..100)})"

  choices = ["Random answer A", "Random answer B", "Random answer C"]
  correct_index = rand(0..2)

  Question.create!(
    game: solo_game,
    lyric_snippet: lyric,
    choices: choices,
    correct_index: correct_index
  )
end

puts "50 questions seeded 🎶"