require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::TodoComment, :config do
  it "registers an offense for a TODO comment" do
    expect_offense(<<~RUBY)
      # TODO: extract this
      ^^^^^^^^^^^^^^^^^^^^ Track TODO, FIXME and HACK notes as tickets, not in comments.
      def foo; end
    RUBY
  end

  it "registers an offense for FIXME and HACK" do
    expect_offense(<<~RUBY)
      foo # FIXME later
          ^^^^^^^^^^^^^ Track TODO, FIXME and HACK notes as tickets, not in comments.
      # HACK around the API
      ^^^^^^^^^^^^^^^^^^^^^ Track TODO, FIXME and HACK notes as tickets, not in comments.
      bar
    RUBY
  end

  it "accepts the words in lower case prose" do
    expect_no_offenses(<<~RUBY)
      # Builds the todo list for the planner
      def todos; end
    RUBY
  end

  it "accepts the keyword inside a longer word" do
    expect_no_offenses(<<~RUBY)
      # Reads TODOS_PATH from the environment
      def path; end
    RUBY
  end
end
