require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::Sleep, :config do
  it "registers an offense for sleep" do
    expect_offense(<<~RUBY)
      sleep 1
      ^^^^^^^ Don't `sleep`: Capybara matchers wait on their own, and a job re-enqueues itself with a delay.
    RUBY
  end

  it "registers an offense for Kernel.sleep" do
    expect_offense(<<~RUBY)
      Kernel.sleep(0.5)
      ^^^^^^^^^^^^^^^^^ Don't `sleep`: Capybara matchers wait on their own, and a job re-enqueues itself with a delay.
    RUBY
  end

  it "accepts a method named sleep on another receiver" do
    expect_no_offenses(<<~RUBY)
      worker.sleep(1)
    RUBY
  end
end
