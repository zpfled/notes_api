require 'rails_helper'

RSpec.describe "Notes", type: :request do
  let!(:user) { User.create!(email: "zach@bark.us") }
  let(:valid_headers) do
    {
      "Accept" => "application/vnd.api+json",
      "Content-Type" => "application/vnd.api+json",
      "Authorization" => "Token #{user.api_token}"
    }
  end

  describe "/index", type: :request do
    let!(:note1) { user.notes.create!(title: "A", body: "B", tags: [ "work" ]) }
    let!(:note2) { user.notes.create!(title: "C", body: "D", tags: [ "home" ]) }

    it "returns 401 when missing Authorization header" do
      get "/notes", headers: valid_headers.except("Authorization")
      expect(response).to have_http_status(:unauthorized)
      body = JSON.parse(response.body)
      expect(body["errors"]).to be_present
      expect(body["errors"].first["status"]).to eq("401")
    end

    it "returns the user's notes" do
      get "/notes", headers: valid_headers
      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      expect(body["data"]).to be_an(Array)
      ids = body["data"].map { |r| r["id"].to_i }
      expect(ids).to match_array([ note1.id, note2.id ])

      resource = body["data"].first
      expect(resource["type"]).to eq("notes")
      expect(resource["attributes"]).to include("title", "body", "tags")
    end

    it "filters to last 7 days when recent=1" do
      old = user.notes.create!(title: "Old", body: "B", tags: [])
      old.update!(created_at: 8.days.ago)

      get "/notes", params: { recent: 1 }, headers: valid_headers
      expect(response).to have_http_status(:ok)

      ids = JSON.parse(response.body)["data"].map { |r| r["id"].to_i }
      expect(ids).to include(note1.id, note2.id)
      expect(ids).not_to include(old.id)
    end

    it "does not show other users' notes" do
      other = User.create!(email: "o@example.com")
      alien = other.notes.create!(title: "Nope", body: "X", tags: [])
      get "/notes", headers: valid_headers
      ids = JSON.parse(response.body)["data"].map { |r| r["id"].to_i }
      expect(ids).not_to include(alien.id)
    end
  end


  describe "/show", type: :request do
    let!(:note)  { user.notes.create!(title: "Question", body: "What if the refrigerator had a nose?", tags: []) }

    it "returns 401 when missing Authorization header" do
      get "/notes/#{note.id}", headers: valid_headers.except("Authorization")
      expect(response).to have_http_status(:unauthorized)
      body = JSON.parse(response.body)
      expect(body["errors"]).to be_present
      expect(body["errors"].first["status"]).to eq("401")
    end

    it "returns 404 when the note is not owned by the current user" do
      other = User.create!(email: "other@example.com")
      get "/notes/#{note.id}", headers: valid_headers.merge("Authorization" => "Token #{other.api_token}")
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body)
      expect(body["errors"].first["status"]).to eq("404")
    end

    it "returns 200 and note" do
      get "/notes/#{note.id}", headers: valid_headers
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)

      expect(body["data"]).to be_present
      expect(body["data"]["type"]).to eq("notes")
      expect(body["data"]["id"]).to eq(note.id.to_s)
      expect(body["data"]["attributes"]).to include(
                                              "title" => "Question",
                                              "body"  => "What if the refrigerator had a nose?",
                                              "tags"  => []
                                            )
    end
  end
end
