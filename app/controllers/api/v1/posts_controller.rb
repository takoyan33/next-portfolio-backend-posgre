module Api
  module V1
    class PostsController < ApplicationController
      def index
        posts = Post.published.order(published_at: :desc, id: :desc)
        render json: { data: posts.as_json(except: :body_markdown), meta: { total: posts.count } }
      end

      def show
        render json: { data: Post.published.find_by!(slug: params[:slug]) }
      end
    end
  end
end
