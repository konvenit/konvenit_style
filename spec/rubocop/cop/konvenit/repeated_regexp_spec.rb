require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::RepeatedRegexp, :config do
  it "registers an offense for each repetition of a regex" do
    expect_offense(<<~'RUBY')
      zip.match?(/\A\d{5}\z/)
      city.match?(/\A\w+\z/)
      other_zip.match?(/\A\d{5}\z/)
                       ^^^^^^^^^^^ Extract the repeated regex to a constant.
    RUBY
  end

  it "registers an offense for a literal that repeats a constant" do
    expect_offense(<<~'RUBY')
      ZIP = /\A\d{5}\z/.freeze
      zip.match?(/\A\d{5}\z/)
                 ^^^^^^^^^^^ Extract the repeated regex to a constant.
    RUBY
  end

  it "registers an offense for a literal above the constant" do
    expect_offense(<<~'RUBY')
      zip.match?(/\A\d{5}\z/)
                 ^^^^^^^^^^^ Extract the repeated regex to a constant.
      ZIP = /\A\d{5}\z/
    RUBY
  end

  it "accepts the same pattern with other options" do
    expect_no_offenses(<<~RUBY)
      city.match?(/berlin/)
      city.match?(/berlin/i)
    RUBY
  end

  it "accepts interpolated regexes, which can differ at runtime" do
    expect_no_offenses(<<~'RUBY')
      first.match?(/\A#{prefix}/)
      second.match?(/\A#{prefix}/)
    RUBY
  end
end
