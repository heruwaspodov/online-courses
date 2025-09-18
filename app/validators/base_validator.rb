# frozen_string_literal: true

class BaseValidator
  attr_reader :params, :errors

  def initialize(params)
    @params = params
    @errors = []
  end

  def valid?
    validate
    errors.empty?
  end

  private

  def validate
    raise NotImplementedError, "#{self.class} has not implemented method '#{__method__}'"
  end

  def add_error(field, message)
    errors << { field => message }
  end
end
