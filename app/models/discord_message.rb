# frozen_string_literal: true

class DiscordMessage
  def initialize(event)
    @event = event
    @content = event.content
  end

  def call
    return unless YoutubeUrl.valid?(url)

    {
      caption: caption,
      discord_message_id: @event.message.id,
      discord_channel_id: @event.channel.id,
      title: title,
      url: url,
      thumbnail: thumbnail,
      user_id: @event.message.author.id
    }
  end

  def only_caption?
    caption.present? && urls.empty?
  end

  def except_youtube?
    url.present? && !YoutubeUrl.valid?(url)
  end

  def urls?
    urls.size >= 2
  end

  private

  def caption
    parse_caption = @content.gsub(URI::DEFAULT_PARSER.make_regexp, '')
    parse_caption.gsub(/(^[[:space:]]+)|([[:space:]]+$)/, '')
  end

  def url
    return unless urls.one?

    urls.first.join
  end

  def urls
    url_regex = %r{(https?://[a-zA-Z0-9\-._~:/?#\[\]@!$&'()*+,;=%]+)}
    @content.scan(url_regex)
  end

  def uri
    Addressable::URI.parse(url)
  end

  def youtube_id
    if movie?
      with_v
    elsif playlist?
      with_playlist
    else
      without_v
    end
  end

  def with_v
    uri.query_values['v']
  end

  def without_v
    uri.to_s.scan(/\w+/)[3]
  end

  def with_playlist
    uri.query_values['list']
  end

  def youtube
    service = Google::Apis::YoutubeV3::YouTubeService.new
    service.key = Rails.application.credentials.youtube[:api_key]
    service
  end

  def title
    item = if playlist?
            youtube_list_playlists_info.items.first
           else
            youtube_list_videos_info.items.first
           end
    return unless item&.snippet

    item.snippet.title
  end

  def thumbnail
    playlist? ? nil : youtube_list_videos_info.items.first.snippet.thumbnails.medium.url
  end

  def playlist?
    url.include?('playlist?list=')
  end

  def movie?
    url.include?('watch?v=')
  end

  def youtube_list_videos_info
    youtube.list_videos('snippet', id: youtube_id)
  end

  def youtube_list_playlists_info
    youtube.list_playlists('snippet,contentDetails', id: youtube_id)
  end
end
