class ApplicationController < ActionController::API
  before_action :authenticate!
  before_action :set_content_type

  rescue_from ActiveRecord::RecordNotFound do |error|
    render json: api_error(
      status: 404,
      title:  "Record Not Found",
      detail: error.message
    ), status: :not_found
  end

  attr_reader :current_user

  private

  def authenticate!
    token = request.headers["Authorization"].to_s.split.last
    @current_user = User.find_by(api_token: token)
    return if @current_user
    render json: api_error(
      status: 401,
      title:  "Unauthorized",
      detail: "Valid API token required in Authorization header"
    ), status: :unauthorized
  end

  def api_error(status:, title:, detail:)
    {
      errors: [
        {
          status: status.to_s,
          title:  title,
          detail: detail
        }
      ]
    }
  end

  def errors_for(record)
    {
      errors: record.errors.map do |e|
        {
          status: "422",
          title:  "Unprocessable Entity",
          detail: "#{e.attribute} #{e.message}",
          source: { pointer: "/data/attributes/#{e.attribute}" }
        }
      end
    }
  end

  def single_resource(resource)
    { data: resource }
  end

  def collection(resources)
    { data: resources.map  }
  end

  def set_content_type
    response.set_header("Content-Type", "application/vnd.api+json")
  end
end
