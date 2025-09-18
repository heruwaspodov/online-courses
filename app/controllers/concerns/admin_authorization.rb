# frozen_string_literal: true

module AdminAuthorization
  extend ActiveSupport::Concern

  private

  def authorize_admin!
    return if current_user&.admin?

    render json: { error: "Forbidden: Admin access required" }, status: :forbidden
  end
end
