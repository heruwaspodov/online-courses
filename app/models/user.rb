# frozen_string_literal: true

class User < ApplicationRecord
  has_secure_password

  has_many :enrollments, dependent: :destroy
  has_many :courses, through: :enrollments
  has_many :attempts, dependent: :destroy

  enum :role, { user: 0, admin: 1 }

  validates :email, presence: true, uniqueness: true
  validates :first_name, presence: true, length: { maximum: 100 }
  validates :last_name, presence: true, length: { maximum: 100 }
  validates :password, presence: true, on: :create
  validates :password, length: { minimum: 6 }, if: -> { password.present? }

  before_create :set_default_role

  private

  def set_default_role
    self.role ||= :user
  end
end
