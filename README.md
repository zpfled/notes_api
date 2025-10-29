# Notes API

A lightweight Rails 8 JSON:API service that allows users to create, view, update, and delete notes with tags.  
Each note belongs to a user, and all endpoints are authenticated via a simple API token.  
The system adheres to a pragmatic subset of the [JSON:API specification](https://jsonapi.org/).

---

## Setup Instructions

**Requirements**
- Ruby 3.3+
- Rails 8.0+
- PostgreSQL 16+

Clone the repository
```bash
git clone https://github.com/zpfled/notes_api.git
```

Navigate to the repo, then run the following commands to setup the database and 
run the server
```bash
bundle install
bin/rails db:setup
bin/rails s
```
Now you should have a user record and a few sample notes to 
work with.

## Testing

Below are sample requests for testing the API locally. 
(Replace `<API_TOKEN>` with the token printed after running `rails db:seed`.)

### List all notes
```bash
curl -X GET http://localhost:3000/notes \
  -H "Authorization: Token <API_TOKEN>" \
  -H "Accept: application/vnd.api+json"
```
Filter notes to just those created in the last 7 days
```bash
curl -X GET "http://localhost:3000/notes?recent=true" \
-H "Authorization: Token <API_TOKEN>" \
-H "Accept: application/vnd.api+json"
```

### Show a single note 
Replace <NOTE_ID> with the id of the note you want to view
```bash
curl -X GET http://localhost:3000/notes/<NOTE_ID> \
  -H "Authorization: Token <API_TOKEN>" \
  -H "Accept: application/vnd.api+json"
```

### Create a note
```bash
curl -X POST http://localhost:3000/notes \
  -H "Authorization: Token <API_TOKEN>" \
  -H "Accept: application/vnd.api+json" \
  -H "Content-Type: application/json" \
  -d '{
    "data": {
      "type": "notes",
      "attributes": {
        "title": "API test note",
        "body": "This note was created via curl!",
        "tags": ["curl", "demo"]
      }
    }
  }'
```

### Update a note
```bash
curl -X PATCH http://localhost:3000/notes/1 \
  -H "Authorization: Token <API_TOKEN>" \
  -H "Accept: application/vnd.api+json" \
  -H "Content-Type: application/json" \
  -d '{
    "data": {
      "type": "notes",
      "attributes": {
        "title": "Updated note title",
        "tags": ["updated", "testing"]
      }
    }
  }'
```

### Destroy a note 
Replace <NOTE_ID> with the id of the note you want to delete
```bash
curl -X DELETE http://localhost:3000/notes/<NOTE_ID> \
  -H "Authorization: Token <API_TOKEN>" \
  -H "Accept: application/vnd.api+json"
```

## Design Decisions

"Build a Rails 7.2+ JSON API for a very simple note-taking system."

Given the prompt, I interpreted the requirement for this API to be for an API that followed 
the [JSON:API spec](https://jsonapi.org/). While the request for a "JSON API" may have simply 
meant "an API that accepts and returns data in a JSON format", I thought that following a known 
specification would lead to a well-structured and extendable program anyway, so I chose to build it
this way. I opted to not use a the `jsonapi-serializer` gem, since it was easy enough
to implement my API with a few methods to handle serialization and I did not want to waste
time figuring out how to use a gem I haven't used before for this exercise.

For a small project like this, I wound up needing very little custom business logic. I put the
filtering mechanism for fetching recent notes in the controller action, since it was the only
filtering option. If I were to add several more filtering options, I would consider moving
that logic to a separate class that was responsible for filtering. Likewise, I would typically 
put serialization into a view file if I was doing anything more complicated than this. As it stands now,
I'm ok with the `note_resource` method where it is now, in the controller.

## Ideas for extension and enhancement
If this were to be a production app, I'd want to add a few things. I'd implement a normalized Tags concept
that would be resilient to typos (e.g. if a user tries to tag a note with "work" and another with "wrok", 
it would validate the tag name and prevent the error). I'd also create an API for the management
of Tags themselves. I would certainly want to offer more options for sorting and filtering
notes. It would be interesting to add the concept of co-owners, so that users could collaborate
on notes. I'd likely also look for a robust, proven authentication solution (such as Devise) instead of
relying on what I've put in place for this exercise.