# frozen_string_literal: true

class RegisterUserService < ApplicationService
  def initialize(params)
    @params = params
  end

  def call
    user = User.new(registration_params)
    Rails.logger.debug { "User params: #{registration_params}" }
    Rails.logger.debug { "User errors: #{user.errors.full_messages}" } unless user.save
    raise StandardError, user.errors.full_messages.join(", ") unless user.save

    token = JsonWebToken.encode(user_id: user.id)
    {
      token: token,
      user: user
    }
  end

  private

  attr_reader :params

  def registration_params
    params.require(:user).permit(:email, :password, :first_name, :last_name)
  end
end
