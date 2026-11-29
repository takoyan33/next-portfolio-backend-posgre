class ExpandPostsForBlog < ActiveRecord::Migration[7.0]
  def up
    add_column :posts, :slug, :string
    add_column :posts, :summary, :text
    add_column :posts, :body_markdown, :text
    add_column :posts, :cover_image_url, :string
    add_column :posts, :status, :string, null: false, default: 'draft'
    add_column :posts, :published_at, :datetime
    execute "UPDATE posts SET slug = 'post-' || id WHERE slug IS NULL"
    change_column_null :posts, :slug, false
    add_index :posts, :slug, unique: true
    add_index :posts, [:status, :published_at]
  end

  def down
    remove_index :posts, [:status, :published_at]
    remove_index :posts, :slug
    remove_column :posts, :published_at
    remove_column :posts, :status
    remove_column :posts, :cover_image_url
    remove_column :posts, :body_markdown
    remove_column :posts, :summary
    remove_column :posts, :slug
  end
end
