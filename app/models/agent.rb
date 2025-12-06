class Agent < ApplicationRecord
  validates :name, presence: true, uniqueness: true, length: { minimum: 2 }
  validates :description, length: { maximum: 500 }
end
