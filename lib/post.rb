class Post
  attr_reader :text, :author, :timestamp

  def initialize(text:, author:, timestamp: nil)
    raise ArgumentError, 'text is required and cannot be empty' if text.nil? || text.strip.empty?
    raise ArgumentError, 'author is required and cannot be empty' if author.nil? || author.strip.empty?

    @text      = text
    @author    = author
    @timestamp = timestamp || Time.now
  end
end