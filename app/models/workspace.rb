class Workspace < ApplicationRecord
  belongs_to :user
  has_many :notes, dependent: :destroy
  has_many :workspace_memberships, dependent: :destroy
  has_many :members, through: :workspace_memberships, source: :user

  scope :publicly_visible, -> { where(is_public: true) }

  validates :name, presence: true, uniqueness: { scope: :user_id }
end
