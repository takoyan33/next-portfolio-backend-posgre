module Api
  module V1
    module Admin
      class PostsController < ApplicationController
        include Authenticable
        before_action :authenticate_request

        def index
          render json: { data: Post.order(updated_at: :desc), meta: { total: Post.count } }
        end

        def show
          render json: { data: Post.find(params[:id]) }
        end

        def create
          post = Post.new(post_params)
          post.save!
          render json: { data: post }, status: :created
        end

        def update
          post = Post.find(params[:id])
          post.update!(post_params)
          render json: { data: post }
        end

        private

        def post_params
          params.require(:post).permit(:title, :slug, :summary, :body_markdown, :cover_image_url, :status)
        end
      end
    end
  end
end
