# frozen_string_literal: true

module IntUtils
  def self.positive_integer_param(value)
    value.to_s.match?(/\A\d+\z/) ? value.to_i : nil
  end
end
