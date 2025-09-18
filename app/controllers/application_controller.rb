# frozen_string_literal: true

class ApplicationController < ActionController::API
  include ExceptionHandler

  before_action :authenticate_request!

  attr_reader :current_user

  private

  def authenticate_request!
    @current_user = AuthorizeApiRequestService.new(request.headers).call[:user]
  rescue ExceptionHandler::MissingToken, ExceptionHandler::InvalidToken, ExceptionHandler::ExpiredSignature
    @current_user = nil
  end
end
