require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::ExampleDescriptionLength, :config do
  let(:cop_config) { { "Max" => 20 } }

  it "registers an offense for a description longer than Max" do
    expect_offense(<<~RUBY)
      it "returns the full name of the user" do
         ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Example description is too long. [33/20]
      end
    RUBY
  end

  it "registers an offense for specify and interpolated descriptions" do
    expect_offense(<<~'RUBY')
      specify "returns #{count} matching suppliers" do
              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Example description is too long. [35/20]
      end
    RUBY
  end

  it "accepts a description of Max characters" do
    expect_no_offenses(<<~RUBY)
      it "returns the name" do
      end
    RUBY
  end
end
