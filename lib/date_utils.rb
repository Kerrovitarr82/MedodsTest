# frozen_string_literal: true

module DateUtils
  def self.calculate_age(date)
    age = Date.today.year - date.year
    age -= 1 if Date.today < date + age.years
    age
  end
end
