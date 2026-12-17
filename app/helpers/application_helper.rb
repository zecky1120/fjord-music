# frozen_string_literal: true

module ApplicationHelper
  def markdown(text) # rubocop:disable Metrics/MethodLength
    return '' if text.blank?

    options = {
      escape_html:       true,
      hard_wrap:         true,
      link_attributes: { rel: 'nofollow', target: '_blank' }
    }

    extensions = {
      autolink:           true,
      superscript:        true,
      disable_indented_code_blocks: true,
      no_intra_emphasis:  true,
      lax_spacing:        true
    }

    renderer = Redcarpet::Render::HTML.new(options)
    markdown = Redcarpet::Markdown.new(renderer, extensions)
    html_content = markdown.render(text)

    sanitize(html_content, tags: %w[p br strong em a h1 h2 h3 h4 h5 ul ol li code pre],
                           attributes: %w[href target rel class])
  end

  def default_meta_tags
    {
      site: '🎶Fjord Music🎵',
      title: 'みんなの今日の一曲',
      reverse: true,
      description: 'こちらはFBC専用のDiscord連携サービスです。特定のチャンネルに投稿されたYouTubeの曲を、本サービスでは、一覧表示したりメンバーごとの曲リストを見ることが出来るサービスです!',
      separator: '|',
      canonical: request.original_url,
      noindex: ! Rails.env.production?,
      icon: [                    #favicon、apple用アイコンを指定する
        { href: image_url('favicon.ico') },
        { href: image_url('apple-touch-icon.png'), rel: 'apple-touch-icon', sizes: '180x180', type: 'image/png' },
      ],
      og: {
        site_name: :site,
        title: :title,
        description: :description,
        type: 'website',
        url: request.original_url,
        image: image_url('ogp-image.png'),
        locale: 'ja_JP',
      }
    }
  end
end
