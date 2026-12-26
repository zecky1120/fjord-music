# frozen_string_literal: true

class DiscordBot
  include Rails.application.routes.url_helpers

  def initialize
    @bot = Discordrb::Bot.new(
      client_id: Rails.application.credentials.discord[:client_id],
      token: Rails.application.credentials.discord[:token],
      intents: [:server_messages, :server_members]
    )
  end

  def run
    member_leave
    member_update
    message
    @bot.run
  end

  private

  def not_logged_in(event)
    user = User.find_by(uid: event.message.author.id)
    return if user

    url = Rails.application.credentials.dig(:fronted_url)
    event.respond("#{event.author.mention}\n初めまして! 👋初めての投稿ですね！\nまずは[ログイン](#{url})からお願いします!")
  end

  def message
    @bot.message do |event|
      not_logged_in(event)

      discord_message = DiscordMessage.new(event)

      if discord_message.only_caption?
        event.respond("#{event.author.mention}\nYoutubeのURLも投稿してください")
        next
      elsif discord_message.urls?
        event.respond("#{event.author.mention}\n2つ以上のURLは登録されません😰 URLは1つの投稿に、1つのみとなります🙇 ")
        next
      elsif discord_message.except_youtube?
        event.respond("#{event.author.mention}\n無効のURLです😓 YoutubeまたはYoutube MusicのURLを入力してください👍")
        next
      end

      video_info = discord_message.call
      next unless video_info

      Video.create_video_info(video_info)
    end
  end

  def member_leave
    @bot.member_leave do |event|
      user_id = event.user.id
      user = User.find_by(uid: user_id)
      user&.destroy
    end
  end

  def member_update
    @bot.member_update do |event|
      uid = event.user.id.to_s
      discord_user = JSON.parse(Discordrb::API::User.resolve(@bot.token, uid))
      username = discord_user['username']
      nickname = discord_user['global_name']
      avatar = chenged_avatar_url(uid, discord_user['avatar'])
      user = User.find_by(uid: uid)
      if user
        user.update!(name: username) if user.name != username
        user.update!(nickname: nickname) if user.nickname != nickname
        user.update!(avatar_url: avatar) if user.avatar_url != avatar
      end
    end
  end

  def chenged_avatar_url(uid, avatar)
    if avatar.nil?
      User.default_avatar(uid)
    else
      Discordrb::API::User.avatar_url(uid, avatar)
    end
  end
end
