require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::MailerPathHelper, :config do
  let(:cop_config) { { "AllowedMethods" => %w[prepend_view_path] } }

  it "registers an offense for a path helper" do
    expect_offense(<<~RUBY)
      @link = booking_path(booking)
              ^^^^^^^^^^^^ Use `booking_url`: a mail has no host to resolve a relative path.
    RUBY
  end

  it "registers an offense for a path helper on url_helpers" do
    expect_offense(<<~RUBY)
      Rails.application.routes.url_helpers.booking_path(booking)
                                           ^^^^^^^^^^^^ Use `booking_url`: a mail has no host to resolve a relative path.
    RUBY
  end

  it "accepts a url helper" do
    expect_no_offenses(<<~RUBY)
      @link = booking_url(booking)
    RUBY
  end

  it "accepts a path on another object" do
    expect_no_offenses(<<~RUBY)
      attachments["offer.pdf"] = File.read(offer.file_path)
    RUBY
  end

  it "accepts a method the mailer defines itself" do
    expect_no_offenses(<<~RUBY)
      class BookingMailer < ApplicationMailer
        def confirmation
          attachments["terms.pdf"] = File.read(terms_path)
        end

        private

        def terms_path
          Rails.root.join("terms.pdf")
        end
      end
    RUBY
  end

  it "accepts the allowed methods" do
    expect_no_offenses(<<~RUBY)
      prepend_view_path "app/views/mails"
    RUBY
  end
end
