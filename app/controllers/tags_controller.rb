class TagsController < ApplicationController
  before_action :authenticate_user!

  def destroy
    tag = Tag.find(params[:id])
    if tag.preset?
      redirect_to tweets_path, alert: "標準のタグは削除できません"
    elsif tag.tweets.exists?
      redirect_to tweets_path, alert: "使われているタグは削除できません"
    else
      tag.destroy
      redirect_to tweets_path
    end
  end
end