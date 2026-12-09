require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::StartsWithAlias, :config do
  it "registers an offense for starts_with? and corrects it" do
    expect_offense(<<~RUBY)
      url.starts_with?("https://")
          ^^^^^^^^^^^^ Use `start_with?` instead of the ActiveSupport alias `starts_with?`.
    RUBY

    expect_correction(<<~RUBY)
      url.start_with?("https://")
    RUBY
  end

  it "registers an offense for ends_with? and corrects it" do
    expect_offense(<<~RUBY)
      name&.ends_with?(".pdf")
            ^^^^^^^^^^ Use `end_with?` instead of the ActiveSupport alias `ends_with?`.
    RUBY

    expect_correction(<<~RUBY)
      name&.end_with?(".pdf")
    RUBY
  end

  it "accepts start_with? and end_with?" do
    expect_no_offenses(<<~RUBY)
      url.start_with?("https://") && name.end_with?(".pdf")
    RUBY
  end
end
