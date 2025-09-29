class Patient < ApplicationRecord
  GENDERS = %w[male female].freeze

  has_many :doctors_patients
  has_many :doctors, through: :doctors_patients

  has_many :bmr_records, dependent: :destroy

  before_validation { self.middle_name = "" if middle_name.nil? }
  validates :first_name, :last_name, :birthday, presence: true
  validates :middle_name, uniqueness: { scope: [:first_name, :last_name, :birthday], allow_nil: true }
  validates :gender, inclusion: { in: GENDERS, message: "%{value} not allowed" }



  scope :by_full_name, ->(full_name) {
    return all if full_name.blank?
    parts = full_name.strip.split(/\s+/)
    return all if parts.empty? || parts.size > 3
    query = all
    parts.each do |part|
      query = query.where(
        "first_name ILIKE :p OR last_name ILIKE :p OR middle_name ILIKE :p",
        p: "#{part}"
      )
    end
    query
  }

  scope :by_gender, ->(gender) {
    gender = gender.to_s.strip.downcase
    GENDERS.include?(gender) ? where(gender: gender) : none
  }

  scope :by_age_range, ->(start_age, end_age) {
    today = Date.today
    query = all
    if start_age.present?
      start_age = IntUtils.positive_integer_param(start_age)
      max_birthday = today - start_age.to_i.years
      query = query.where("birthday <= ?", max_birthday)
    end
    if end_age.present?
      end_age = IntUtils.positive_integer_param(end_age)
      min_birthday = today - (end_age.to_i + 1).years + 1.day
      query = query.where("birthday >= ?", min_birthday)
    end
    query
  }
end
