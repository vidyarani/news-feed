require 'spec_helper'
require_relative '../lib/post'
require_relative '../lib/news_feed_service'
require_relative '../lib/publisher'

RSpec.describe Publisher do
  before(:each) { NewsFeedService.instance.reset! }

  let(:feed) { NewsFeedService.instance }

  describe '#initialize' do
    it 'has a name' do
      publisher = Publisher.new(name: 'BBC', feed: feed)

      expect(publisher.name).to eq('BBC')
    end

    it 'raises ArgumentError when name is missing' do
      expect {
        Publisher.new(feed: feed)
      }.to raise_error(ArgumentError, /name/)
    end

    it 'raises ArgumentError when name is empty' do
      expect {
        Publisher.new(name: '', feed: feed)
      }.to raise_error(ArgumentError, /name/)
    end

    it 'raises ArgumentError when feed is missing' do
      expect {
        Publisher.new(name: 'BBC')
      }.to raise_error(ArgumentError, /feed/)
    end
  end

  describe '#publish' do
    it 'creates a Post with itself as the author and pushes to the feed' do
      publisher = Publisher.new(name: 'BBC', feed: feed)
      publisher.publish('Markets up 2%')

      posts = feed.latest
      expect(posts.size).to eq(1)
      expect(posts.first.text).to eq('Markets up 2%')
      expect(posts.first.author).to eq('BBC')
    end

    it 'returns the created Post' do
      publisher = Publisher.new(name: 'CNN', feed: feed)
      post = publisher.publish('Breaking news')

      expect(post).to be_a(Post)
      expect(post.text).to eq('Breaking news')
    end

    it 'raises ArgumentError when text is empty' do
      publisher = Publisher.new(name: 'BBC', feed: feed)

      expect {
        publisher.publish('')
      }.to raise_error(ArgumentError, /text/)
    end
  end
end