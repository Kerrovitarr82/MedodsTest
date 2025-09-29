class BmrRecord < ApplicationRecord
  belongs_to :patient

  validates :value, :formula, presence: true
end
