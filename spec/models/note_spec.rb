require "rails_helper"

RSpec.describe Note, type: :model do
  describe "scopes" do
    let!(:user) { User.create!(email: "zach@bark.us") }
    let!(:work_note) { user.notes.create!(title: "Work", body: "Work harder, not smarter", tags: [ "work", "ideas" ]) }
    let!(:home_note) { user.notes.create!(title: "Home", body: "Don't buy a goat", tags: [ "home" ]) }

    it ".recent returns notes from last 7 days" do
      old = user.notes.create!(title: "old", body: "Last week's ideas", tags: [])
      old.update!(created_at: 8.days.ago)

      recent_ids = Note.recent.pluck(:id)
      expect(recent_ids).to include(work_note.id, home_note.id)
      expect(recent_ids).not_to include(old.id)
    end
  end
end
