class TweetsController < ApplicationController
    before_action :authenticate_user!, only: [:new, :create, :edit, :update, :destroy]
    before_action :ensure_correct_user, only: [:edit, :update, :destroy]
  def index
    if params[:tag].present? && user_signed_in?
      tag = Tag.find_or_create_by(name: params[:tag])
      flash.now[:alert] = "タグ名にスペースは使えません" unless tag.persisted?
    end
        @tweets = Tweet.all

        if params[:tag_ids]
      @tweets = @tweets.to_a
      params[:tag_ids].each do |key, value|
        if value == "1"
          @tweets = @tweets & Tag.find_by(name: key).tweets.to_a
        end
      end
    end
  end

      def new
    @tweet = Tweet.new
  end

  def create
    tweet = Tweet.new(tweet_params)
    tweet.user_id = current_user.id
    if tweet.save!
      redirect_to :action => "index"
    else
      redirect_to :action => "new"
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
    tweet = Tweet.find(params[:id])
    if tweet.update(tweet_params)
      redirect_to :action => "show", :id => tweet.id
    else
      redirect_to :action => "edit", :id => tweet.id
    end
  end
  def destroy
    tweet = Tweet.find(params[:id])
    tweet.destroy
    redirect_to action: :index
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
