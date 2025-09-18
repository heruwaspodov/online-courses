# frozen_string_literal: true

class PageLimitValidator < BaseValidator
  def initialize(params)
    super
    @page = params[:page]
    @limit = params[:limit]
  end

  private

  def validate
    validate_page
    validate_limit
  end

  def validate_page
    if @page.blank?
      add_error(:page, "Page parameter is required")
    elsif @page.to_i <= 0
      add_error(:page, "Page must be a positive integer")
    end
  end

  def validate_limit
    if @limit.blank?
      add_error(:limit, "Limit parameter is required")
    elsif @limit.to_i <= 0
      add_error(:limit, "Limit must be a positive integer")
    elsif @limit.to_i > 100
      add_error(:limit, "Limit cannot exceed 100")
    end
  end
end
