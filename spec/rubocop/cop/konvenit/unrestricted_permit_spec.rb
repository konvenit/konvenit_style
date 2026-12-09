require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::UnrestrictedPermit, :config do
  it "registers an offense for permit!" do
    expect_offense(<<~RUBY)
      params.require(:user).permit!
                            ^^^^^^^ Permit each attribute by name: `permit!` accepts every key.
    RUBY
  end

  it "registers an offense for an open hash" do
    expect_offense(<<~RUBY)
      params.require(:message).permit(:content, metadata: {})
                                                ^^^^^^^^^^^^ Permit the nested keys by name: an open hash accepts every key.
    RUBY
  end

  it "registers an offense for an open hash in a nested permit" do
    expect_offense(<<~RUBY)
      params.permit(offer: [:price, { details: {} }])
                                      ^^^^^^^^^^^ Permit the nested keys by name: an open hash accepts every key.
    RUBY
  end

  it "accepts named nested keys and scalar arrays" do
    expect_no_offenses(<<~RUBY)
      params.require(:message).permit(:content, tag_ids: [], metadata: [:source, :channel])
    RUBY
  end
end
