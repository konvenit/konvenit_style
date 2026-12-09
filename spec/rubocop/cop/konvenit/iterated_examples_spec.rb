require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::IteratedExamples, :config do
  it "registers an offense for examples generated in a loop" do
    expect_offense(<<~RUBY)
      %w[draft sent].each do |state|
      ^^^^^^^^^^^^^^^^^^^ Write each example out instead of generating it in a loop.
        it "accepts \#{state}" do
        end
      end
    RUBY
  end

  it "registers an offense for contexts and shared examples generated in a loop" do
    expect_offense(<<~RUBY)
      ROLES.each_with_index do |role, index|
      ^^^^^^^^^^^^^^^^^^^^^ Write each example out instead of generating it in a loop.
        let(:position) { index }

        context "with \#{role}" do
        end
      end
    RUBY
  end

  it "accepts a loop inside an example" do
    expect_no_offenses(<<~RUBY)
      it "accepts every state" do
        %w[draft sent].each do |state|
          expect(offer.accepts?(state)).to be(true)
        end
      end
    RUBY
  end

  it "registers an offense for a numbered block parameter loop" do
    expect_offense(<<~'RUBY')
      ROLES.each do
      ^^^^^^^^^^ Write each example out instead of generating it in a loop.
        it "accepts #{_1}" do
        end
      end
    RUBY
  end
end
