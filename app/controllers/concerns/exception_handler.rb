# frozen_string_literal: true

module ExceptionHandler
  extend ActiveSupport::Concern

  class ExpiredSignature < StandardError; end
  class InvalidToken < StandardError; end
  class MissingToken < StandardError; end
  class InvalidCredentials < StandardError; end

  included do
    rescue_from ExceptionHandler::ExpiredSignature, with: :expired_signature
    rescue_from ExceptionHandler::InvalidToken, with: :invalid_token
    rescue_from ExceptionHandler::MissingToken, with: :missing_token
    rescue_from ExceptionHandler::InvalidCredentials, with: :invalid_credentials
  end

  private

  def expired_signature(_error)
    render json: { error: "Signature has expired" }, status: :unauthorized
  end

  def invalid_token(_error)
    render json: { error: "Invalid token" }, status: :unauthorized
  end

  def missing_token(_error)
    render json: { error: "Missing token" }, status: :unauthorized
  end

  def invalid_credentials(_error)
    render json: { error: "Invalid credentials" }, status: :unauthorized
  end
end
