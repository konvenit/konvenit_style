require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::UnpairedBangMethod, :config do
  let(:cop_config) { { "AllowedMethods" => ["save!"] } }

  it "registers an offense for a bang method without a counterpart" do
    expect_offense(<<~RUBY)
      class Payment
        def process_payment!; end
            ^^^^^^^^^^^^^^^^ Define `process_payment` as well, or drop the `!`: a bang marks the dangerous twin of a method.
      end
    RUBY
  end

  it "registers an offense for a class method without a counterpart" do
    expect_offense(<<~RUBY)
      class Payment
        def self.import!; end
                 ^^^^^^^ Define `import` as well, or drop the `!`: a bang marks the dangerous twin of a method.

        def import; end
      end
    RUBY
  end

  it "registers an offense in a class << self block" do
    expect_offense(<<~RUBY)
      module Importer
        class << self
          def run!; end
              ^^^^ Define `run` as well, or drop the `!`: a bang marks the dangerous twin of a method.
        end

        def run; end
      end
    RUBY
  end

  it "accepts a bang method next to its counterpart" do
    expect_no_offenses(<<~RUBY)
      class Payment
        def process!; end

        def process; end

        def self.import!; end

        def self.import; end
      end
    RUBY
  end

  it "accepts allowed methods" do
    expect_no_offenses(<<~RUBY)
      class Payment < ApplicationRecord
        def save!; end
      end
    RUBY
  end

  it "accepts a pair defined with private def" do
    expect_no_offenses(<<~RUBY)
      class Payment
        private def process!; end
        private def process; end
      end
    RUBY
  end

  it "accepts a pair defined in a class_methods block" do
    expect_no_offenses(<<~RUBY)
      module Importable
        class_methods do
          def import!; end

          def import; end
        end
      end
    RUBY
  end

  it "accepts a class method pair split between def self. and class << self" do
    expect_no_offenses(<<~RUBY)
      class Payment
        def self.import!; end

        class << self
          def import; end
        end
      end
    RUBY
  end

  it "accepts the negation operator" do
    expect_no_offenses(<<~RUBY)
      class Flag
        def !; end
      end
    RUBY
  end
end
