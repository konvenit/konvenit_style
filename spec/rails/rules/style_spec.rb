require "spec_helper"

RSpec.describe "Style, naming and metrics rules" do
  it "Style/AndOr prefers && over and" do
    expect(<<~RUBY).to violate("Style/AndOr")
      notify if paid and confirmed
    RUBY

    expect(<<~RUBY).not_to violate("Style/AndOr")
      notify if paid && confirmed
    RUBY
  end

  it "Style/HashSyntax uses the colon syntax" do
    expect("call(:user => user)\n").to violate("Style/HashSyntax")

    expect(<<~RUBY).not_to violate("Style/HashSyntax")
      call(user: user)
    RUBY
  end

  it "Style/DefWithParentheses omits empty parentheses in a definition" do
    expect(<<~RUBY).to violate("Style/DefWithParentheses")
      def total()
        1
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/DefWithParentheses")
      def total
        1
      end
    RUBY
  end

  it "Style/MethodDefParentheses puts parameters in parentheses" do
    expect(<<~RUBY).to violate("Style/MethodDefParentheses")
      def total tax
        tax
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/MethodDefParentheses")
      def total(tax)
        tax
      end
    RUBY
  end

  it "Style/RedundantFreeze freezes no immutable values" do
    expect(<<~RUBY).to violate("Style/RedundantFreeze")
      LIMIT = 1.freeze
    RUBY

    expect(<<~RUBY).not_to violate("Style/RedundantFreeze")
      CITIES = ["Berlin"].freeze
    RUBY
  end

  it "Style/StringLiterals prefers double quotes" do
    expect(<<~RUBY).to violate("Style/StringLiterals")
      city = 'Berlin'
    RUBY

    expect(<<~RUBY).not_to violate("Style/StringLiterals")
      city = "Berlin"
    RUBY
  end

  it "Style/ParenthesesAroundCondition omits parentheses around a condition" do
    expect(<<~RUBY).to violate("Style/ParenthesesAroundCondition")
      if (paid)
        notify
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/ParenthesesAroundCondition")
      if paid
        notify
      end
    RUBY
  end

  it "Style/HashTransformKeys prefers transform_keys" do
    expect(<<~RUBY).to violate("Style/HashTransformKeys")
      prices.merge(fees).to_h { |key, value| [key.to_s, value] }
    RUBY

    expect(<<~RUBY).not_to violate("Style/HashTransformKeys")
      prices.merge(fees).transform_keys(&:to_s)
    RUBY
  end

  it "Style/HashTransformValues prefers transform_values" do
    expect(<<~RUBY).to violate("Style/HashTransformValues")
      prices.merge(fees).to_h { |key, value| [key, value.to_i] }
    RUBY

    expect(<<~RUBY).not_to violate("Style/HashTransformValues")
      prices.merge(fees).transform_values(&:to_i)
    RUBY
  end

  it "Style/RedundantReturn omits return on the last line" do
    expect(<<~RUBY).to violate("Style/RedundantReturn")
      def total
        return 1
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/RedundantReturn")
      def total
        1
      end
    RUBY
  end

  it "Style/Semicolon ends no line with a semicolon" do
    expect(<<~RUBY).to violate("Style/Semicolon")
      total = 1;
    RUBY

    expect(<<~RUBY).not_to violate("Style/Semicolon")
      total = 1
    RUBY
  end

  it "Style/ColonMethodCall calls methods with a dot" do
    expect(<<~RUBY).to violate("Style/ColonMethodCall")
      Booking::find(1)
    RUBY

    expect(<<~RUBY).not_to violate("Style/ColonMethodCall")
      Booking.find(1)
    RUBY
  end

  it "Style/TrivialAccessors prefers attr_reader over a trivial reader" do
    expect(<<~RUBY).to violate("Style/TrivialAccessors")
      class Booking
        def city
          @city
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/TrivialAccessors")
      class Booking
        attr_reader :city
      end
    RUBY
  end

  it "Style/RedundantSort prefers max_by over sort_by with last" do
    expect(<<~RUBY).to violate("Style/RedundantSort")
      bookings.sort_by(&:total).last
    RUBY

    expect(<<~RUBY).not_to violate("Style/RedundantSort")
      bookings.max_by(&:total)
    RUBY
  end

  it "Style/GuardClause prefers a guard clause over nesting" do
    expect(<<~RUBY).to violate("Style/GuardClause")
      def confirm
        if paid?
          notify
          save!
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/GuardClause")
      def confirm
        return unless paid?

        notify
        save!
      end
    RUBY
  end

  it "Style/ImplicitRuntimeError raises a named exception class" do
    expect(<<~RUBY).to violate("Style/ImplicitRuntimeError")
      raise "Not paid"
    RUBY

    expect(<<~RUBY).not_to violate("Style/ImplicitRuntimeError")
      raise NotPaidError, "Not paid"
    RUBY
  end

  it "Style/OpenStructUse avoids OpenStruct" do
    expect(<<~RUBY).to violate("Style/OpenStructUse")
      OpenStruct.new(status: 1)
    RUBY

    expect(<<~RUBY).not_to violate("Style/OpenStructUse")
      Result = Data.define(:status)
    RUBY
  end

  it "Naming/PredicatePrefix allows no is_ prefix on predicates" do
    expect(<<~RUBY).to violate("Naming/PredicatePrefix")
      def is_paid?
        true
      end
    RUBY

    expect(<<~RUBY).not_to violate("Naming/PredicatePrefix")
      def paid?
        true
      end
    RUBY
  end

  it "Metrics/MethodLength limits methods to ten lines" do
    expect("def total\n#{"  add\n" * 11}end\n").to violate("Metrics/MethodLength")
    expect("def total\n#{"  add\n" * 10}end\n").not_to violate("Metrics/MethodLength")
  end

  it "Style/BlockComments avoids block comments" do
    expect(<<~RUBY).to violate("Style/BlockComments")
      =begin
      net total
      =end
    RUBY

    expect(<<~RUBY).not_to violate("Style/BlockComments")
      # net total
    RUBY
  end

  it "Style/ClassVars avoids class variables" do
    expect(<<~RUBY).to violate("Style/ClassVars")
      class Booking
        @@limit = 1
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/ClassVars")
      class Booking
        LIMIT = 1
      end
    RUBY
  end

  it "Style/UnlessElse allows no unless with else" do
    expect(<<~RUBY).to violate("Style/UnlessElse")
      unless paid
        remind
      else
        thank
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/UnlessElse")
      if paid
        thank
      else
        remind
      end
    RUBY
  end

  it "Style/NestedTernaryOperator nests no ternaries" do
    expect(<<~RUBY).to violate("Style/NestedTernaryOperator")
      paid ? 1 : (open ? 2 : 3)
    RUBY

    expect(<<~RUBY).not_to violate("Style/NestedTernaryOperator")
      paid ? 1 : 2
    RUBY
  end
end
