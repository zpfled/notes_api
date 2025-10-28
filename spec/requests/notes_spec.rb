require 'rails_helper'

RSpec.describe "Notes", type: :request do

  describe "/show", type: :request do
    let!(:owner) { User.create!(email: "zach@bark.us") }
    let!(:note)  { owner.notes.create!(title: "Question", body: "What if the refrigerator had a nose?", tags: []) }

    let(:headers) do
      {
        "Accept" => "application/vnd.api+json",
        "Content-Type" => "application/vnd.api+json"
      }
    end

    it "returns 401 when missing Authorization header" do
      get "/notes/#{note.id}", headers: headers
      expect(response).to have_http_status(:unauthorized)
      body = JSON.parse(response.body)
      expect(body["errors"]).to be_present
      expect(body["errors"].first["status"]).to eq("401")
    end

    it "returns 404 when the note is not owned by the current user" do
      other = User.create!(email: "other@example.com")
      get "/notes/#{note.id}", headers: headers.merge("Authorization" => "Token #{other.api_token}")
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body)
      expect(body["errors"].first["status"]).to eq("404")
    end

    it "returns 200 and JSON:API envelope for the owner" do
      get "/notes/#{note.id}", headers: headers.merge("Authorization" => "Token #{owner.api_token}")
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
