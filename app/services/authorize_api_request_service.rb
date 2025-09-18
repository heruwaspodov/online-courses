# frozen_string_literal: true

class AuthorizeApiRequestService < ApplicationService
  def initialize(headers = {})
    @headers = headers
  end

  # Service entry point - return valid user object
  def call
    {
      user: user
    }
  end

  private

  attr_reader :headers

  def user
    # Check if user is in the database
    @user ||= User.find(decoded_auth_token[:user_id]) if decoded_auth_token
  rescue ActiveRecord::RecordNotFound => e
    # Raise exception that will be handled in the controller
    raise(
      ExceptionHandler::InvalidToken,
      "User not found (#{e.message})"
    )
  end

  # Decode authentication token
  def decoded_auth_token
    @decoded_auth_token ||= JsonWebToken.decode(http_auth_header)
  rescue ExceptionHandler::InvalidToken, ExceptionHandler::ExpiredSignature, ExceptionHandler::MissingToken => e
    # Re-raise these specific exceptions
    raise e
  rescue StandardError => e
    # Catch any other errors and treat them as invalid token
    raise ExceptionHandler::InvalidToken, e.message
  end

  # Extract token from header
  def http_auth_header
    return headers["Authorization"].split.last if headers["Authorization"].present?

    raise(ExceptionHandler::MissingToken, "Missing token")
  end
end
