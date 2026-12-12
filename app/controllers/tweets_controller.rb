class TweetsController < ApplicationController
    before_action :authenticate_user!, only: [:new, :create, :edit, :update, :destroy]
    before_action :ensure_correct_user, only: [:edit, :update, :destroy]
  def index
    if params[:tag].present? && user_signed_in?
      tag = Tag.find_or_create_by(name: params[:tag])
      flash.now[:alert] = "タグ名にスペースは使えません" unless tag.persisted?
    end
        @tweets = Tweet.order(created_at: :desc)
        if params[:region].present?
          @tweets = @tweets.where(region: params[:region])
        end
        if params[:time_slot].present? && Tweet::TIME_SLOTS.key?(params[:time_slot])
          @tweets = @tweets.where(visit_time: Tweet::TIME_SLOTS[params[:time_slot]])
        end
        if params[:keyword].present?
          q = "%#{ActiveRecord::Base.sanitize_sql_like(params[:keyword].strip.downcase)}%"
          @tweets = @tweets.where("LOWER(title) LIKE :q OR LOWER(area) LIKE :q OR LOWER(body) LIKE :q", q: q)
        end

        if params[:tag_ids]
      @tweets = @tweets.to_a
      params[:tag_ids].each do |key, value|
        if value == "1"
          @tweets = @tweets & Tag.find_by(name: key).tweets.to_a
        end
      end
    end

    per_page = 12
    all_tweets = @tweets.to_a
    @total_pages = (all_tweets.size.to_f / per_page).ceil
    @current_page = params[:page].to_i
    @current_page = 1 if @current_page < 1
    @current_page = @total_pages if @total_pages > 0 && @current_page > @total_pages
    @tweets = all_tweets.slice((@current_page - 1) * per_page, per_page) || []
  end

      def new
    @tweet = Tweet.new
  end

  def create
    @tweet = Tweet.new(tweet_params)
    @tweet.user_id = current_user.id
    if @tweet.save
      redirect_to tweets_path, notice: "投稿しました。"
    else
      render :new, status: :unprocessable_entity
    end
  end
  def show
    @tweet = Tweet.find(params[:id])
    @comments = @tweet.comments.includes(:user).order(:created_at)
    @comment = Comment.new
  end
  def edit
    @tweet = Tweet.find(params[:id])
  end
  def update
    @tweet = Tweet.find(params[:id])
    if @tweet.update(tweet_params)
      redirect_to tweet_path(@tweet), notice: "更新しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end
  def destroy
    tweet = Tweet.find(params[:id])
    tweet.destroy
    redirect_to tweets_path, notice: "投稿を削除しました。"
  end

  private
  def ensure_correct_user
    tweet = Tweet.find(params[:id])
    unless tweet.user_id == current_user.id
      redirect_to tweets_path
    end
  end
  def tweet_params
    params.require(:tweet).permit(
      :title,
      :region,
      :area,
      :visit_time,
      :body,
      :image,
      :latitude,
      :longitude,
      tag_ids: []
    )
  end
end
