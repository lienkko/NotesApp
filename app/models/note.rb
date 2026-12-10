class Note < ApplicationRecord
  IMAGE_CONTENT_TYPES = %w[image/jpeg image/png image/gif image/webp image/avif].freeze

  belongs_to :user
  belongs_to :workspace
  has_many :note_tags, dependent: :destroy
  has_many :tags, through: :note_tags
  belongs_to :category, optional: true
  has_many_attached :images
  has_many_attached :files

  validates :title, presence: true, length: { maximum: 255 }
  validates :body, presence: true
  validate :images_must_be_supported_image_types

  def tag_names
    @tag_names || tags.pluck(:name).join(", ")
  end

  def tag_names=(value)
    @tag_names = value
  end

  def assign_tag_names
    names = tag_names.to_s
                  .split(",")
                  .map { |name| name.strip.downcase }
                  .reject(&:blank?)
                  .uniq
    self.tags = names.map do |name|
      Tag.find_or_create_by(name: name)
    end
  end

  private

  def images_must_be_supported_image_types
    images.each do |image|
      unless IMAGE_CONTENT_TYPES.include?(image.blob.content_type)
        errors.add(:images, "должны быть изображениями в поддерживаемом формате")
      end
    end
  end
end
