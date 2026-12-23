require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::UnauthorizedController, :config do
  let(:cop_config) do
    { "AuthorizingMethods" => %w[authorize! authorize_resource load_and_authorize_resource skip_authorization_check] }
  end

  it "registers an offense for a controller that never authorizes" do
    expect_offense(<<~RUBY)
      class BookingsController < ApplicationController
            ^^^^^^^^^^^^^^^^^^ Authorize every action with `authorize!` or `authorize_resource`.
        def index; end
      end
    RUBY
  end

  it "registers an offense for web_access alone, which only authenticates" do
    expect_offense(<<~RUBY)
      class Admin::BookingsController < ::ApplicationController
            ^^^^^^^^^^^^^^^^^^^^^^^^^ Authorize every action with `authorize!` or `authorize_resource`.
        web_access { allow_logged_in :employee }

        def index; end
      end
    RUBY
  end

  it "accepts authorize! in an action or a before_action" do
    expect_no_offenses(<<~RUBY)
      class BookingsController < ApplicationController
        before_action :load_booking

        def show; end

        private

        def load_booking
          authorize! :read, @booking
        end
      end
    RUBY
  end

  it "accepts authorize_resource" do
    expect_no_offenses(<<~RUBY)
      class BookingsController < ApplicationController
        authorize_resource :booking

        def show; end
      end
    RUBY
  end

  it "accepts skip_authorization_check" do
    expect_no_offenses(<<~RUBY)
      class HealthController < ApplicationController
        skip_authorization_check

        def show; end
      end
    RUBY
  end

  it "accepts a controller with another parent, which may authorize" do
    expect_no_offenses(<<~RUBY)
      class Admin::BookingsController < Admin::BaseController
        def index; end
      end
    RUBY
  end

  it "accepts a controller without public actions" do
    expect_no_offenses(<<~RUBY)
      class Admin::BaseController < ApplicationController
        layout "admin"

        private

        def load_shop; end
      end
    RUBY
  end
end
