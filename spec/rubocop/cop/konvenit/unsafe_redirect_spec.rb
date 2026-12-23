require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::UnsafeRedirect, :config do
  it "registers an offense for a param" do
    expect_offense(<<~RUBY)
      redirect_to params[:return_to]
                  ^^^^^^^^^^^^^^^^^^ Wrap the target in `url_from`: a redirect to user input can leave our site.
    RUBY
  end

  it "registers an offense for a param with a fallback" do
    expect_offense(<<~RUBY)
      redirect_to params[:return_to].presence || root_path, notice: "Saved"
                  ^^^^^^^^^^^^^^^^^^ Wrap the target in `url_from`: a redirect to user input can leave our site.
    RUBY
  end

  it "registers an offense for a param in a condition's branch" do
    expect_offense(<<~RUBY)
      redirect_to(back? ? params.fetch(:return_to) : root_path)
                          ^^^^^^^^^^^^^^^^^^^^^^^^ Wrap the target in `url_from`: a redirect to user input can leave our site.
    RUBY
  end

  it "registers an offense for a string that starts with a param" do
    expect_offense(<<~'RUBY')
      redirect_to "#{params[:return_to]}?saved=1"
                     ^^^^^^^^^^^^^^^^^^ Wrap the target in `url_from`: a redirect to user input can leave our site.
    RUBY
  end

  it "registers an offense for the referer" do
    expect_offense(<<~RUBY)
      redirect_to request.referer || root_path
                  ^^^^^^^^^^^^^^^ Wrap the target in `url_from`: a redirect to user input can leave our site.
    RUBY
  end

  it "registers an offense for a URL stored in the session" do
    expect_offense(<<~RUBY)
      redirect_to session.delete(:return_to) || session[:back]
                  ^^^^^^^^^^^^^^^^^^^^^^^^^^ Wrap the target in `url_from`: a redirect to user input can leave our site.
                                                ^^^^^^^^^^^^^^ Wrap the target in `url_from`: a redirect to user input can leave our site.
    RUBY
  end

  it "accepts url_from" do
    expect_no_offenses(<<~RUBY)
      redirect_to url_from(params[:return_to]) || settings_path
    RUBY
  end

  it "accepts a param as an argument of a route" do
    expect_no_offenses(<<~RUBY)
      redirect_to booking_path(params[:id], return_to: params[:return_to])
      redirect_to action: "show", id: params[:id]
    RUBY
  end

  it "accepts a param that only decides the target" do
    expect_no_offenses(<<~RUBY)
      redirect_to params[:back] ? bookings_path : root_path
    RUBY
  end

  it "accepts a string with a fixed start" do
    expect_no_offenses(<<~'RUBY')
      redirect_to "/bookings/#{params[:id]}"
    RUBY
  end
end
