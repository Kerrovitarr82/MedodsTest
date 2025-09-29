# frozen_string_literal: true

class BmrService
  def self.calculate(patient, formula)
    age = DateUtils.calculate_age(patient.birthday)
    formula = formula.downcase.strip
    case formula
    when "mifflin"
      calculate_mifflin(patient, age)
    when "harris_benedict"
      calculate_harris_benedict(patient, age)
    else
      raise ArgumentError, "Unknown formula: #{formula}"
    end

  end

  class << self
    private

    def calculate_mifflin(patient, age)
      if patient.gender == "male"
        10 * patient.weight + 6.25 * patient.height - 5 * age + 5
      else
        10 * patient.weight + 6.25 * patient.height - 5 * age - 161
      end
    end

    def calculate_harris_benedict(patient, age)
      if patient.gender == "male"
        66.473 + (13.7516 * patient.weight) + (5.0033 * patient.height) - (6.755 * age)
      else
        655.0955 + (9.5634 * patient.weight) + (1.8496 * patient.height) - (4.6756 * age)
      end
    end
  end
end
