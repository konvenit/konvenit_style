require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::CacheExpiry, :config do
  it "registers an offense for a fetch without an expiry" do
    expect_offense(<<~RUBY)
      Rails.cache.fetch("ranking") { rank }
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Set `expires_in`: an entry without an expiry outlives the reason it was correct.
    RUBY
  end

  it "registers an offense for a fetch with a block argument" do
    expect_offense(<<~RUBY)
      Rails.cache.fetch("ranking", skip_nil: true, &block)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Set `expires_in`: an entry without an expiry outlives the reason it was correct.
    RUBY
  end

  it "registers an offense for a write without an expiry" do
    expect_offense(<<~RUBY)
      Rails.cache.write("ranking", rank)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Set `expires_in`: an entry without an expiry outlives the reason it was correct.
    RUBY
  end

  it "registers an offense when only the cached value names expires_in" do
    expect_offense(<<~RUBY)
      Rails.cache.write("token", { value: token, expires_in: 60 })
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Set `expires_in`: an entry without an expiry outlives the reason it was correct.
    RUBY
  end

  it "accepts an expiry" do
    expect_no_offenses(<<~RUBY)
      Rails.cache.fetch("ranking", expires_in: 1.hour) { rank }
      Rails.cache.write("ranking", rank, expires_at: Date.tomorrow.beginning_of_day)
      Rails.cache.write("ranking", rank, { expires_in: 1.hour })
    RUBY
  end

  it "accepts options it cannot read" do
    expect_no_offenses(<<~RUBY)
      Rails.cache.fetch("ranking", **options) { rank }
      Rails.cache.fetch("ranking", options) { rank }
      Rails.cache.write("ranking", rank, options)
    RUBY
  end

  it "accepts a fetch without a block, which only reads" do
    expect_no_offenses(<<~RUBY)
      Rails.cache.fetch("ranking")
    RUBY
  end

  it "accepts a fetch on another object" do
    expect_no_offenses(<<~RUBY)
      settings.fetch("ranking") { rank }
    RUBY
  end
end
