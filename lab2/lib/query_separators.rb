# The handout uses both ?name=Mo&location=Ne and ?name=Mo;location=Ne.
# Rack 3 only recognizes &, so normalize separators before Rack parses params.
class QuerySeparators
  def initialize(app)
    @app = app
  end

  def call(env)
    env['QUERY_STRING'] = env.fetch('QUERY_STRING', '').tr(';', '&')
    @app.call(env)
  end
end
