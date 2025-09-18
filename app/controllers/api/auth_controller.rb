# frozen_string_literal: true

module Api
  class AuthController < Api::BaseController
    skip_before_action :authenticate_request!, only: %i[login logout]

    def login
      user = find_and_authenticate_user
      if user
        render_login_success(user)
      else
        render_error(["Invalid email or password"], :unauthorized)
      end
    end

    def logout
      render_success({ data: { message: "Logged out successfully" } })
    end

    private

    def find_and_authenticate_user
      user = User.find_by(email: params[:email])
      user if user&.authenticate(params[:password])
    end

    def render_login_success(user)
      token = JsonWebToken.encode(user_id: user.id)
      render_success({
                       data: {
                         token: token,
                         user: user_data(user)
                       }
                     })
    end

    def user_data(user)
      {
        id: user.id,
        email: user.email,
        first_name: user.first_name,
        last_name: user.last_name,
        role: user.role
      }
    end
  end
end
