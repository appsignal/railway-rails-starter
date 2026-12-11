# AppSignal configuration: https://docs.appsignal.com/ruby/configuration
#
# Everything comes from environment variables, so this file holds no secrets:
#
#   APPSIGNAL_PUSH_API_KEY  Your Push API key. AppSignal reads it from the
#                           environment, so it's not set in this file.
#   APPSIGNAL_APP_NAME      The app name in AppSignal. Optional, defaults to
#                           "Railway Rails Starter".
#
# Values set here override environment variables, so the name falls back to
# the environment variable before using the default.
Appsignal.configure do |config|
  # Report only from production, and only once a Push API key is set. Without
  # a key, AppSignal stays off and the app works as normal.
  push_api_key = ENV["APPSIGNAL_PUSH_API_KEY"].to_s.strip
  config.active = config.env?(:production) && !push_api_key.empty?

  app_name = ENV["APPSIGNAL_APP_NAME"].to_s.strip
  config.name = app_name.empty? ? "Railway Rails Starter" : app_name
end
