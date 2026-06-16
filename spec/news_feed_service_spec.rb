require 'spec_helper'
require_relative '../lib/post'
require_relative '../lib/publisher'
require_relative '../lib/news_feed_service'

RSpec.describe NewsFeedService do
  before(:each) { NewsFeedService.instance.reset! }

  let(:feed) { NewsFeedService.instance }

  describe '.instance' do
    it 'always returns the same object' do
      expect(NewsFeedService.instance).to be(NewsFeedService.instance)
    end

    it 'cannot be instantiated with new' do
      expect { NewsFeedService.new }.to raise_error(NoMethodError)
    end
  end

  describe '#reset!' do
    it 'clears all posts from the store' do
      Publisher.new(name: 'BBC', feed: feed).publish('Some news')
      expect(feed.latest.size).to eq(1)

      feed.reset!

      expect(feed.latest).to be_empty
    end
  end

  describe '#latest' do
    context 'when no posts exist' do
      it 'returns an empty array' do
        expect(feed.latest).to eq([])
      end
    end

    context 'with posts from a single publisher' do
      it 'returns all posts' do
        bbc = Publisher.new(name: 'BBC', feed: feed)
        bbc.publish('First news')
        bbc.publish('Second news')

        expect(feed.latest.size).to eq(2)
      end

      it 'returns posts in descending order by timestamp' do
        bbc = Publisher.new(name: 'BBC', feed: feed)
        bbc.publish('Oldest news')
        sleep(0.01)
        bbc.publish('Latest news')

        posts = feed.latest
        expect(posts.first.text).to eq('Latest news')
        expect(posts.last.text).to eq('Oldest news')
      end
    end

    context 'with posts from multiple publishers' do
      it 'merges posts from all publishers' do
        bbc = Publisher.new(name: 'BBC', feed: feed)
        cnn = Publisher.new(name: 'CNN', feed: feed)
        reuters = Publisher.new(name: 'Reuters', feed: feed)

        bbc.publish('BBC story')
        cnn.publish('CNN story')
        reuters.publish('Reuters story')

        authors = feed.latest.map(&:author)
        expect(authors).to contain_exactly('BBC', 'CNN', 'Reuters')
      end

      it 'sorts all posts across publishers by timestamp descending' do
        bbc = Publisher.new(name: 'BBC', feed: feed)
        cnn = Publisher.new(name: 'CNN', feed: feed)

        bbc.publish('BBC old')
        sleep(0.01)
        cnn.publish('CNN new')
        sleep(0.01)
        bbc.publish('BBC newest')

        texts = feed.latest.map(&:text)
        expect(texts).to eq(['BBC newest', 'CNN new', 'BBC old'])
      end
    end

    context 'with since: parameter (time-window interface)' do
      it 'returns all posts when since: is nil' do
        bbc = Publisher.new(name: 'BBC', feed: feed)
        bbc.publish('Story one')
        bbc.publish('Story two')

        expect(feed.latest(since: nil).size).to eq(2)
      end

      it 'returns only posts at or after the given time' do
        bbc = Publisher.new(name: 'BBC', feed: feed)

        old_time = Time.now - 100
        recent_time = Time.now - 10

        old_post    = Post.new(text: 'Old news',    author: 'BBC', timestamp: old_time)
        recent_post = Post.new(text: 'Recent news', author: 'BBC', timestamp: recent_time)

        feed.add_post(old_post)
        feed.add_post(recent_post)

        cutoff = Time.now - 50
        results = feed.latest(since: cutoff)

        expect(results.size).to eq(1)
        expect(results.first.text).to eq('Recent news')
      end

      it 'returns empty array when no posts fall within the time window' do
        bbc = Publisher.new(name: 'BBC', feed: feed)

        old_post = Post.new(text: 'Very old', author: 'BBC', timestamp: Time.now - 1000)
        feed.add_post(old_post)

        results = feed.latest(since: Time.now - 10)
        expect(results).to be_empty
      end
    end
  end
end