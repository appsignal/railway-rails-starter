Rails.application.routes.draw do
  # Health check. Set it as the healthcheck path in Railway. Returns 200 if the app boots
  # without exceptions, and 500 otherwise.
  get "up" => "rails/health#show", as: :rails_health_check

  # Raises an exception on purpose, to test that errors reach AppSignal.
  get "error" => "pages#error", as: :test_error

  root "pages#home"
end
