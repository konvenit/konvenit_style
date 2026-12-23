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

  it "Style/CaseLikeIf prefers case over a long elsif chain" do
    expect(<<~RUBY).to violate("Style/CaseLikeIf")
      if state == "open"
        1
      elsif state == "paid"
        2
      elsif state == "done"
        3
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/CaseLikeIf")
      case state
      when "open" then 1
      when "paid" then 2
      when "done" then 3
      end
    RUBY
  end

  it "Style/ClassMethodsDefinitions defines class methods with def self" do
    expect(<<~RUBY).to violate("Style/ClassMethodsDefinitions")
      class Booking
        class << self
          def recent; end
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/ClassMethodsDefinitions")
      class Booking
        def self.recent; end
      end
    RUBY
  end

  it "Style/EachWithObject prefers each_with_object for filling a hash" do
    expect(<<~RUBY).to violate("Style/EachWithObject")
      rooms.reduce({}) do |sizes, room|
        sizes[room.id] = room.size
        sizes
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/EachWithObject")
      rooms.each_with_object({}) { |room, sizes| sizes[room.id] = room.size }
    RUBY
  end

  it "Style/MultilineTernaryOperator keeps a ternary on one line" do
    expect(<<~RUBY).to violate("Style/MultilineTernaryOperator")
      state = paid ?
        "paid" :
        "open"
    RUBY

    expect(<<~RUBY).not_to violate("Style/MultilineTernaryOperator")
      state = paid ? "paid" : "open"
    RUBY
  end

  it "Style/ParallelAssignment assigns one variable per line" do
    expect(<<~RUBY).to violate("Style/ParallelAssignment")
      first, second = 1, 2
    RUBY

    expect(<<~RUBY).not_to violate("Style/ParallelAssignment")
      first = 1
      second = 2
    RUBY
  end

  it "Style/PreferredHashMethods prefers key? over has_key?" do
    expect(<<~RUBY).to violate("Style/PreferredHashMethods")
      options.has_key?(:city)
    RUBY

    expect(<<~RUBY).not_to violate("Style/PreferredHashMethods")
      options.key?(:city)
    RUBY
  end

  it "Style/ArrayFirstLast prefers first over [0]" do
    expect(<<~RUBY).to violate("Style/ArrayFirstLast")
      rooms[0]
    RUBY

    expect(<<~RUBY).not_to violate("Style/ArrayFirstLast")
      rooms.first
    RUBY
  end

  it "Style/ClassAndModuleChildren nests modules and classes" do
    expect(<<~RUBY).to violate("Style/ClassAndModuleChildren")
      class Bookings::Creator
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/ClassAndModuleChildren")
      module Bookings
        class Creator
        end
      end
    RUBY
  end

  it "Style/CollectionMethods prefers map over its alias collect" do
    expect(<<~RUBY).to violate("Style/CollectionMethods")
      rooms.collect { |room| room.size + 1 }
    RUBY

    expect(<<~RUBY).not_to violate("Style/CollectionMethods")
      rooms.map { |room| room.size + 1 }
    RUBY
  end

  it "Style/MutableConstant freezes constants" do
    expect(<<~RUBY).to violate("Style/MutableConstant")
      STATES = ["open", "paid"]
    RUBY

    expect(<<~RUBY).not_to violate("Style/MutableConstant")
      STATES = ["open", "paid"].freeze
    RUBY
  end

  it "Style/OptionHash prefers keyword arguments over an options hash" do
    expect(<<~RUBY).to violate("Style/OptionHash")
      def book(options = {}); end
    RUBY

    expect(<<~RUBY).not_to violate("Style/OptionHash")
      def book(city:, params: {}); end
      def self.call(params = {}); end
    RUBY
  end

  it "Style/RedundantSelf omits self where it is not needed" do
    expect(<<~RUBY).to violate("Style/RedundantSelf")
      def label
        self.city
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/RedundantSelf")
      def label
        city
      end
    RUBY
  end

  it "Style/RescueModifier allows no rescue nil" do
    expect(<<~RUBY).to violate("Style/RescueModifier")
      total = parse(input) rescue nil
    RUBY

    expect(<<~RUBY).not_to violate("Style/RescueModifier")
      total = parse(input)
    RUBY
  end

  it "Style/RescueStandardError names the exception class" do
    expect(<<~RUBY).to violate("Style/RescueStandardError")
      begin
        charge
      rescue => e
        report(e)
      end
    RUBY

    expect(<<~RUBY).not_to violate("Style/RescueStandardError")
      begin
        charge
      rescue PaymentError => e
        report(e)
      end
    RUBY
  end

  it "Style/Send prefers public_send over send" do
    expect(<<~RUBY).to violate("Style/Send")
      booking.send(:confirm)
    RUBY

    expect(<<~RUBY).not_to violate("Style/Send")
      booking.public_send(:confirm)
    RUBY
  end

  it "Style/StringConcatenation prefers interpolation over concatenation" do
    expect(<<~RUBY).to violate("Style/StringConcatenation")
      "Hotel " + name
    RUBY

    expect(<<~'RUBY').not_to violate("Style/StringConcatenation")
      "Hotel #{name}"
    RUBY
  end

  it "Style/SymbolArray prefers %i for symbols" do
    expect(<<~RUBY).to violate("Style/SymbolArray")
      [:open, :paid]
    RUBY

    expect(<<~RUBY).not_to violate("Style/SymbolArray")
      %i[open paid]
    RUBY
  end

  it "Style/WordArray prefers %w for words" do
    expect(<<~RUBY).to violate("Style/WordArray")
      ["open", "paid"]
    RUBY

    expect(<<~RUBY).not_to violate("Style/WordArray")
      %w[open paid]
    RUBY
  end

  it "Style/TrailingCommaInArrayLiteral ends a multi-line array with a comma" do
    expect(<<~RUBY).to violate("Style/TrailingCommaInArrayLiteral")
      rooms = [
        suite,
        studio
      ]
    RUBY

    expect(<<~RUBY).not_to violate("Style/TrailingCommaInArrayLiteral")
      rooms = [
        suite,
        studio,
      ]
      sizes = [1, 2]
    RUBY
  end

  it "Style/TrailingCommaInHashLiteral ends a multi-line hash with a comma" do
    expect(<<~RUBY).to violate("Style/TrailingCommaInHashLiteral")
      room = {
        size: 1,
        city: "Berlin"
      }
    RUBY

    expect(<<~RUBY).not_to violate("Style/TrailingCommaInHashLiteral")
      room = {
        size: 1,
        city: "Berlin",
      }
      other = { size: 1, city: "Berlin" }
    RUBY
  end

  it "Naming/AccessorMethodName allows no get_ prefix" do
    expect(<<~RUBY).to violate("Naming/AccessorMethodName")
      def get_name; end
    RUBY

    expect(<<~RUBY).not_to violate("Naming/AccessorMethodName")
      def name; end
    RUBY
  end

  it "Metrics/ParameterLists limits a method to four positional parameters" do
    expect(<<~RUBY).to violate("Metrics/ParameterLists")
      def book(city, day, rooms, guests, notes); end
    RUBY

    expect(<<~RUBY).not_to violate("Metrics/ParameterLists")
      def book(city, day, rooms, guests); end
      def move(city:, day:, rooms:, guests:, notes:); end
    RUBY
  end
end
