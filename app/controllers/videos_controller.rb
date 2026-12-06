# frozen_string_literal: true

class VideosController < ApplicationController
  before_action :set_search_form, only: [:index]

  def index
    @videos = @q.result(distinct: true).includes(:user).order(created_at: :desc)
  end
end
