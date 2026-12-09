require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::HelperMethod, :config do
  let(:cop_config) { { "AllowedMethods" => ["current_user"] } }

  it "registers an offense for each helper method" do
    expect_offense(<<~RUBY)
      class ProjectsController < ApplicationController
        helper_method :project_title, :current_user, :budget_label
                      ^^^^^^^^^^^^^^ Move `project_title` into a presenter instead of a controller helper method.
                                                     ^^^^^^^^^^^^^ Move `budget_label` into a presenter instead of a controller helper method.
      end
    RUBY
  end

  it "accepts the allowed accessors" do
    expect_no_offenses(<<~RUBY)
      class ApplicationController < ActionController::Base
        helper_method :current_user
      end
    RUBY
  end

  it "registers an offense for helper methods in a symbol array" do
    expect_offense(<<~RUBY)
      helper_method %i[project_title current_user]
                       ^^^^^^^^^^^^^ Move `project_title` into a presenter instead of a controller helper method.
    RUBY
  end
end
