class AddBodyMarkdownToPortfolios < ActiveRecord::Migration[7.0]
  def change
    add_column :portfolios, :body_markdown, :text
  end
end
