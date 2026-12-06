# frozen_string_literal: true

class UsersController < ApplicationController
  def show
    @user = User.find(params[:id])
    @q = @user.videos.ransack(params[:q])
    @videos = @q.result.order(created_at: :desc)
  end
end
