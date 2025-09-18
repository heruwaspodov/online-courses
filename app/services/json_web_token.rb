# frozen_string_literal: true

class JsonWebToken
  class << self
    def encode(payload, exp = 24.hours.from_now)
      payload[:exp] = exp.to_i

      JWT.encode(payload, Rails.application.secret_key_base, "HS256")
    end

    def decode(token)
      body = JWT.decode(token, Rails.application.secret_key_base, true, algorithm: "HS256")
      ActiveSupport::HashWithIndifferentAccess.new(body[0])
    rescue JWT::DecodeError, JWT::VerificationError => e
      raise ExceptionHandler::InvalidToken, e.message
    rescue JWT::ExpiredSignature => e
      raise ExceptionHandler::ExpiredSignature, e.message
    end
  end
end
