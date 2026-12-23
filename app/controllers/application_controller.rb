# frozen_string_literal: true

class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  add_flash_types :success, :info, :danger

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  include SessionsHelper
  include PagesHelper

  before_action :check_logged_in, :set_search_form

  def check_logged_in
    return if current_user

    redirect_to root_path
  end

  private

  def set_search_form
    @q = Video.ransack(params[:q])
    @users = User.order(name: :asc)
  end
end
