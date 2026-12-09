require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::ControllerSpec, :config do
  it "registers an offense on the first line of a controller spec" do
    expect_offense(<<~RUBY, "/app/spec/controllers/offers_controller_spec.rb")
      require "rails_helper"
      ^^^^^^^^^^^^^^^^^^^^^^ Cover the flow with a request or feature spec instead of a new controller spec.

      RSpec.describe OffersController do
      end
    RUBY
  end

  it "accepts a request spec" do
    expect_no_offenses(<<~RUBY, "/app/spec/requests/offers_spec.rb")
      require "rails_helper"
    RUBY
  end
end
