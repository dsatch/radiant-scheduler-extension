class Page < ApplicationRecord
  include RadiantScheduler::Schedulable

  belongs_to :parent, class_name: "Page", optional: true
  has_many :children, class_name: "Page", foreign_key: :parent_id, dependent: :destroy

  validates :title, :slug, presence: true
end
