Mime::Type.register "application/vnd.api+json", :jsonapi unless Mime::Type.lookup_by_extension(:jsonapi)

# Reuse the JSON parser for :jsonapi
ActionDispatch::Request.parameter_parsers ||= {}
ActionDispatch::Request.parameter_parsers[:jsonapi] =
  ActionDispatch::Request.parameter_parsers[:json]
