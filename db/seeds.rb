# Clear existing data
Note.destroy_all
User.destroy_all

# Create a demo user
user = User.create!(email: "zach@bark.us")

puts "Created user:"
puts "  Email: #{user.email}"
puts "  API Token: #{user.api_token}"

# Seed some notes for that user
notes = [
  { title: "Meeting Notes", body: "Discussed Q4 goals and KPIs.", tags: [ "work", "planning" ] },
  { title: "Grocery List", body: "Eggs, milk, bread, cheese.", tags: [ "personal", "shopping" ] },
  { title: "Workout Plan", body: "Monday: Push, Tuesday: Pull, Wednesday: Legs", tags: [ "fitness" ] },
  { title: "Project Ideas", body: "Build a lightweight JSON:API client gem.", tags: [ "dev", "ideas" ] }
]


notes.each do |attrs|
  user.notes.create!(attrs)
end

# Backdating a note so that filtering by "recent notes" will leave this one out
user.notes.last.update(created_at: 2.weeks.ago)

puts "Seeded #{user.notes.count} notes."
