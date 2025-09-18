# frozen_string_literal: true

module Api
  class UsersController < Api::BaseController
    skip_before_action :authenticate_request!, only: [:create]

    def create
      service = RegisterUserService.new(params)
      result = service.call
      serialized_user = UserSerializer.new(result[:user]).serializable_hash[:data]
      render_success({
                       data: {
                         token: result[:token],
                         user: serialized_user[:attributes]
                       }
                     }, :created)
    rescue StandardError => e
      render_error([e.message], :unprocessable_entity)
    end

    def profile
      unless current_user
        render_error(["Unauthorized: Authentication required"], :unauthorized)
        return
      end

      serialized_user = UserSerializer.new(current_user).serializable_hash[:data]
      render_success({
                       data: serialized_user[:attributes]
                     })
    end
  end
end
