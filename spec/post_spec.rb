require 'spec_helper'
require_relative '../lib/post'

RSpec.describe Post do
  describe '#initialize' do
    context 'with valid attributes' do
      it 'creates a post with text, author and timestamp' do
        time = Time.now
        post = Post.new(text: 'Breaking news!', author: 'BBC', timestamp: time)

        expect(post.text).to eq('Breaking news!')
        expect(post.author).to eq('BBC')
        expect(post.timestamp).to eq(time)
      end

      it 'defaults timestamp to Time.now when not provided' do
        before = Time.now
        post = Post.new(text: 'Hello', author: 'CNN')
        after = Time.now

        expect(post.timestamp).to be_between(before, after)
      end

      it 'always stores timestamp as a Time object' do
        post = Post.new(text: 'Hello', author: 'CNN')

        expect(post.timestamp).to be_a(Time)
      end
    end

    context 'with invalid attributes' do
      it 'raises ArgumentError when text is missing' do
        expect {
          Post.new(author: 'BBC')
        }.to raise_error(ArgumentError, /text/)
      end

      it 'raises ArgumentError when text is empty' do
        expect {
          Post.new(text: '', author: 'BBC')
        }.to raise_error(ArgumentError, /text/)
      end

      it 'raises ArgumentError when author is missing' do
        expect {
          Post.new(text: 'Hello')
        }.to raise_error(ArgumentError, /author/)
      end

      it 'raises ArgumentError when author is empty' do
        expect {
          Post.new(text: 'Hello', author: '')
        }.to raise_error(ArgumentError, /author/)
      end
    end
  end
end