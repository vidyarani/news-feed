require_relative 'post'

class Publisher
  attr_reader :name

  def initialize(name:, feed:)
    raise ArgumentError, 'name is required and cannot be empty' if name.nil? || name.to_s.strip.empty?
    raise ArgumentError, 'feed is required' if feed.nil?

    @name = name
    @feed = feed
  end

  def publish(text)
    post = Post.new(text: text, author: @name)
    @feed.add_post(post)
    post
  end
end