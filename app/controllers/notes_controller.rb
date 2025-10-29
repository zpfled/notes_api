class NotesController < ApplicationController


  def create
    note = current_user.notes.new(note_params)

    if note.save
      render json: single_resource(note_resource(note)), status: :created
    else
      render json: { errors: note.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def index
    notes = current_user.notes.order(created_at: :desc)
    notes = notes.recent if params[:recent].present?
    render json: collection(notes.map { |note| note_resource(note) }), status: :ok
  end

  def show
    render json: single_resource(note_resource(note)), status: :ok
  end

  def update
    attrs = params.require(:data).require(:attributes).permit(:title, :body, tags: [])
    if note.update(attrs)
      render json: single_resource(note_resource(note)), status: :ok
    else
      render json: errors_for(note), status: :unprocessable_entity
    end
  end

  def destroy
    note.destroy
    head :no_content
  end

  private

  def note
    @note ||= current_user.notes.find(params[:id])
  end

  def note_params
    params.require(:data).require(:attributes).permit(:title, :body, tags: [])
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
