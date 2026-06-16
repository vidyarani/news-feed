class NewsFeedService
  private_class_method :new

  def self.instance
    @instance ||= new
  end

  def initialize
    @posts = []
  end

  def add_post(post)
    @posts << post
  end

  def latest(since: nil)
    result = @posts
    result = result.select { |p| p.timestamp >= since } if since
    result.sort_by { |p| -p.timestamp.to_f }
  end

  # Test helper — resets in-memory store between specs
  def reset!
    @posts = []
  end
end