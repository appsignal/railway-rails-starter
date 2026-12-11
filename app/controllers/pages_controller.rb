class PagesController < ApplicationController
  # Raised by /error so you can check that errors reach AppSignal.
  class TestError < StandardError; end

  def home
    @appsignal_active = Appsignal.active?
    @push_api_key_set = ENV["APPSIGNAL_PUSH_API_KEY"].to_s.strip.present?
  end

  def error
    raise TestError, "Test error from the Railway Rails Starter. If you see this in AppSignal, error reporting works."
  end
end
