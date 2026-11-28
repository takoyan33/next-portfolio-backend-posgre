class Post < ApplicationRecord
  validates :title, presence: true, length: { maximum: 200 }
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/ }
  validates :summary, length: { maximum: 500 }
  validates :body_markdown, length: { maximum: 100_000 }
  validates :status, inclusion: { in: %w[draft published] }
  validates :body_markdown, presence: true, if: :published?
  validate :cover_image_is_https

  scope :published, -> { where(status: 'published') }

  before_validation :set_published_at

  def published?
    status == 'published'
  end

  private

  def set_published_at
    self.published_at ||= Time.current if published?
  end

  def cover_image_is_https
    return if cover_image_url.blank?
    uri = URI.parse(cover_image_url)
    errors.add(:cover_image_url, 'must be an HTTPS URL') unless uri.is_a?(URI::HTTPS) && uri.host.present?
  rescue URI::InvalidURIError
    errors.add(:cover_image_url, 'must be an HTTPS URL')
  end
end
