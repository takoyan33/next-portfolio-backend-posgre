class Portfolio < ApplicationRecord
  validates :body_markdown, length: { maximum: 100_000 }, allow_nil: true
end
