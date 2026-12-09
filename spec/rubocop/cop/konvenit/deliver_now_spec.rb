require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::DeliverNow, :config do
  it "registers an offense for deliver_now" do
    expect_offense(<<~RUBY)
      BookingMailer.confirmation(booking).deliver_now
                                          ^^^^^^^^^^^ Use `deliver_later`: `deliver_now` blocks the request until the mail is sent.
    RUBY
  end

  it "registers an offense for deliver_now!" do
    expect_offense(<<~RUBY)
      BookingMailer.confirmation(booking).deliver_now!
                                          ^^^^^^^^^^^^ Use `deliver_later`: `deliver_now` blocks the request until the mail is sent.
    RUBY
  end

  it "accepts deliver_later" do
    expect_no_offenses(<<~RUBY)
      BookingMailer.confirmation(booking).deliver_later
    RUBY
  end
end
