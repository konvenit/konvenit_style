require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::TicketReferenceComment, :config do
  it "registers an offense for a ticket number in a comment" do
    expect_offense(<<~RUBY)
      # Skips archived offers, see MP-12345
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Put ticket numbers in commits, branches and pull requests, not in comments.
      def offers; end
    RUBY
  end

  it "registers an offense for a trailing comment" do
    expect_offense(<<~RUBY)
      retry_count = 3 # MP-1
                      ^^^^^^ Put ticket numbers in commits, branches and pull requests, not in comments.
    RUBY
  end

  it "accepts identifiers that look like ticket numbers" do
    expect_no_offenses(<<~RUBY)
      # Encodes the file as UTF-8 and hashes it with SHA-256
      def checksum; end
    RUBY
  end

  context "with a configured pattern" do
    let(:cop_config) { { "Pattern" => "\\b(MP|AN)-\\d+\\b" } }

    it "registers an offense for every configured project" do
      expect_offense(<<~RUBY)
        # Requested in AN-42
        ^^^^^^^^^^^^^^^^^^^^ Put ticket numbers in commits, branches and pull requests, not in comments.
        def report; end
      RUBY
    end
  end
end
