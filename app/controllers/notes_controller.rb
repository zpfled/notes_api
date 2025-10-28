class NotesController < ApplicationController

  def show
    render json: single_resource(note_resource(note))
  end

  private

  def note
    @note ||= current_user.notes.find(params[:id])
  end

  def note_resource(note)
    {
      type: "notes",
      id: note.id.to_s,
      attributes: {
        title: note.title,
        body:  note.body,
        tags:  note.tags,
        created_at: note.created_at&.iso8601,
        updated_at: note.updated_at&.iso8601
      }
    }
  end
end
