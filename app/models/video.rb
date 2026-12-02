# frozen_string_literal: true

class Video < ApplicationRecord
  belongs_to :user

  validates :discord_channel_id, :discord_message_id, :title, :url, :user, presence: true

  scope :created_within, ->(period) {
    case period.to_s
    when '1_month'
      where(created_at: 1.month.ago..)
    when '6_months'
      where(created_at: 6.months.ago..)
    when '1_year'
      where(created_at: 1.year.ago..)
    else
      all
    end
  }

  def self.create_video_info(discord_message)
    user = User.find_by(uid: discord_message[:user_id])

    create!(
      **discord_message,
      user: user
    )
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[title caption created_at user_id]
  end

  def self.ransackable_associations(_auth_object = nil)
     %w[user]
  end

  def self.ransackable_scopes(_auth_object = nil)
    %i[created_within]
  end
end
