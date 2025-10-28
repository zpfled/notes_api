class Note < ApplicationRecord
  belongs_to :user

  validates :title, presence: true
  validates :body,  presence: true

  scope :recent, -> { where("created_at >= ?", 7.days.ago) }
end
