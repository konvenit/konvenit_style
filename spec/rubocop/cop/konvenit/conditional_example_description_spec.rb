require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::ConditionalExampleDescription, :config do
  it "registers an offense for a description with a conditional" do
    expect_offense(<<~RUBY)
      it "returns the user if admin" do
         ^^^^^^^^^^^^^^^^^^^^^^^^^^^ Move the condition into a `context "when ..."` block.
      end
    RUBY
  end

  it "registers an offense for when and unless" do
    expect_offense(<<~RUBY)
      it "raises when the offer is locked" do
         ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Move the condition into a `context "when ..."` block.
      end
      it "sends the mail unless muted" do
         ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Move the condition into a `context "when ..."` block.
      end
    RUBY
  end

  it "accepts a description without a conditional and a context with one" do
    expect_no_offenses(<<~RUBY)
      context "when admin" do
        it "returns the user" do
        end
      end
    RUBY
  end
end
