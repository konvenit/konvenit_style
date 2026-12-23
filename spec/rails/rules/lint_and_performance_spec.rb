require "spec_helper"

RSpec.describe "Lint, security and performance rules" do
  it "Lint/AmbiguousOperator requires parentheses around a splat argument" do
    expect(<<~RUBY).to violate("Lint/AmbiguousOperator")
      notify *users
    RUBY

    expect(<<~RUBY).not_to violate("Lint/AmbiguousOperator")
      notify(*users)
    RUBY
  end

  it "Lint/DuplicateRequire requires a file once" do
    expect(<<~RUBY).to violate("Lint/DuplicateRequire")
      require "json"
      require "json"
    RUBY

    expect(<<~RUBY).not_to violate("Lint/DuplicateRequire")
      require "json"
      require "yaml"
    RUBY
  end

  it "Lint/ErbNewArguments passes ERB options as keywords" do
    expect(<<~RUBY).to violate("Lint/ErbNewArguments")
      ERB.new(template, nil, "-")
    RUBY

    expect(<<~RUBY).not_to violate("Lint/ErbNewArguments")
      ERB.new(template, trim_mode: "-")
    RUBY
  end

  it "Lint/RequireParentheses requires parentheses around a compound argument" do
    expect(<<~RUBY).to violate("Lint/RequireParentheses")
      if day.is? "monday" && open
        notify
      end
    RUBY

    expect(<<~RUBY).not_to violate("Lint/RequireParentheses")
      if day.is?("monday") && open
        notify
      end
    RUBY
  end

  it "Lint/RedundantStringCoercion omits to_s in an interpolation" do
    expect(<<~'RUBY').to violate("Lint/RedundantStringCoercion")
      "Total: #{total.to_s}"
    RUBY

    expect(<<~'RUBY').not_to violate("Lint/RedundantStringCoercion")
      "Total: #{total}"
    RUBY
  end

  it "Lint/UselessAssignment assigns no unused variables" do
    expect(<<~RUBY).to violate("Lint/UselessAssignment")
      def total
        tax = 1
        2
      end
    RUBY

    expect(<<~RUBY).not_to violate("Lint/UselessAssignment")
      def total
        tax = 1
        tax + 2
      end
    RUBY
  end

  it "Lint/DeprecatedClassMethods avoids deprecated class methods" do
    expect(<<~RUBY).to violate("Lint/DeprecatedClassMethods")
      File.exists?(path)
    RUBY

    expect(<<~RUBY).not_to violate("Lint/DeprecatedClassMethods")
      File.exist?(path)
    RUBY
  end

  it "Performance/BindCall prefers bind_call" do
    expect(<<~RUBY).to violate("Performance/BindCall")
      method.bind(booking).call(1)
    RUBY

    expect(<<~RUBY).not_to violate("Performance/BindCall")
      method.bind_call(booking, 1)
    RUBY
  end

  it "Performance/FlatMap prefers flat_map over map with flatten" do
    expect(<<~RUBY).to violate("Performance/FlatMap")
      orders.map { |order| order.items }.flatten(1)
    RUBY

    expect(<<~RUBY).to violate("Performance/FlatMap")
      orders.map { |order| order.items }.flatten
    RUBY

    expect(<<~RUBY).not_to violate("Performance/FlatMap")
      orders.flat_map { |order| order.items }
    RUBY
  end

  it "Performance/RedundantMerge assigns a single key directly" do
    expect(<<~RUBY).to violate("Performance/RedundantMerge")
      options = {}
      options.merge!(city: "Berlin")
      notify
    RUBY

    expect(<<~RUBY).not_to violate("Performance/RedundantMerge")
      options = {}
      options[:city] = "Berlin"
      notify
    RUBY
  end

  it "Performance/StartWith prefers start_with? over an anchored regex" do
    expect(<<~'RUBY').to violate("Performance/StartWith")
      city.match?(/\ABer/)
    RUBY

    expect(<<~RUBY).not_to violate("Performance/StartWith")
      city.start_with?("Ber")
    RUBY
  end

  it "Performance/EndWith prefers end_with? over an anchored regex" do
    expect(<<~'RUBY').to violate("Performance/EndWith")
      city.match?(/lin\z/)
    RUBY

    expect(<<~RUBY).not_to violate("Performance/EndWith")
      city.end_with?("lin")
    RUBY
  end

  it "Performance/ReverseEach prefers reverse_each" do
    expect(<<~RUBY).to violate("Performance/ReverseEach")
      items.reverse.each { |item| item.save! }
    RUBY

    expect(<<~RUBY).not_to violate("Performance/ReverseEach")
      items.reverse_each { |item| item.save! }
    RUBY
  end

  it "Performance/StringReplacement prefers tr over gsub for single characters" do
    expect(<<~RUBY).to violate("Performance/StringReplacement")
      city.gsub("a", "b")
    RUBY

    expect(<<~RUBY).not_to violate("Performance/StringReplacement")
      city.tr("a", "b")
    RUBY
  end

  it "Performance/DeletePrefix prefers delete_prefix" do
    expect(<<~'RUBY').to violate("Performance/DeletePrefix")
      city.sub(/\ABer/, "")
    RUBY

    expect(<<~RUBY).not_to violate("Performance/DeletePrefix")
      city.delete_prefix("Ber")
    RUBY
  end

  it "Performance/DeleteSuffix prefers delete_suffix" do
    expect(<<~'RUBY').to violate("Performance/DeleteSuffix")
      city.sub(/lin\z/, "")
    RUBY

    expect(<<~RUBY).not_to violate("Performance/DeleteSuffix")
      city.delete_suffix("lin")
    RUBY
  end

  it "Performance/BlockGivenWithExplicitBlock checks an explicit block directly" do
    expect(<<~RUBY).to violate("Performance/BlockGivenWithExplicitBlock")
      def each_item(&block)
        items.each(&block) if block_given?
      end
    RUBY

    expect(<<~RUBY).not_to violate("Performance/BlockGivenWithExplicitBlock")
      def each_item(&block)
        items.each(&block) if block
      end
    RUBY
  end

  it "Performance/Caller reads one stack frame" do
    expect(<<~RUBY).to violate("Performance/Caller")
      caller[1]
    RUBY

    expect(<<~RUBY).not_to violate("Performance/Caller")
      caller(2..2).first
    RUBY
  end

  it "Performance/CompareWithBlock prefers sort_by over sort with a block" do
    expect(<<~RUBY).to violate("Performance/CompareWithBlock")
      items.sort { |a, b| a.total <=> b.total }
    RUBY

    expect(<<~RUBY).not_to violate("Performance/CompareWithBlock")
      items.sort_by(&:total)
    RUBY
  end

  it "Performance/ConstantRegexp builds a regex of constants once" do
    expect(<<~'RUBY').to violate("Performance/ConstantRegexp")
      def valid?(code)
        code.match?(/\A#{PREFIX}/)
      end
    RUBY

    expect(<<~'RUBY').not_to violate("Performance/ConstantRegexp")
      def valid?(code)
        code.match?(/\A#{PREFIX}/o)
      end
    RUBY
  end

  it "Performance/DoubleStartEndWith passes several prefixes to one start_with?" do
    expect(<<~RUBY).to violate("Performance/DoubleStartEndWith")
      url.start_with?("http:") || url.start_with?("https:")
    RUBY

    expect(<<~RUBY).not_to violate("Performance/DoubleStartEndWith")
      url.start_with?("http:", "https:")
    RUBY
  end

  it "Performance/RedundantBlockCall prefers yield over block.call" do
    expect(<<~RUBY).to violate("Performance/RedundantBlockCall")
      def each_item(&block)
        block.call(1)
      end
    RUBY

    expect(<<~RUBY).not_to violate("Performance/RedundantBlockCall")
      def each_item
        yield(1)
      end
    RUBY
  end

  it "Performance/RegexpMatch prefers match? in a condition" do
    expect(<<~RUBY).to violate("Performance/RegexpMatch")
      notify if city =~ /Ber+/
    RUBY

    expect(<<~RUBY).not_to violate("Performance/RegexpMatch")
      notify if city.match?(/Ber+/)
    RUBY
  end

  it "Performance/StringInclude prefers include? over a literal regex" do
    expect(<<~RUBY).to violate("Performance/StringInclude")
      city.match?(/erl/)
    RUBY

    expect(<<~RUBY).not_to violate("Performance/StringInclude")
      city.include?("erl")
    RUBY
  end

  it "Performance/CollectionLiteralInLoop builds a literal once, outside the loop" do
    expect(<<~RUBY).to violate("Performance/CollectionLiteralInLoop")
      items.each { |item| { open: 1 }.key?(item) }
    RUBY

    expect(<<~RUBY).not_to violate("Performance/CollectionLiteralInLoop")
      states = { open: 1 }
      items.each { |item| states.key?(item) }
    RUBY
  end

  it "Performance/MapCompact prefers filter_map over map with compact" do
    expect(<<~RUBY).to violate("Performance/MapCompact")
      items.map(&:city).compact
    RUBY

    expect(<<~RUBY).not_to violate("Performance/MapCompact")
      items.filter_map(&:city)
    RUBY
  end

  it "Performance/SelectMap prefers filter_map over select with map" do
    expect(<<~RUBY).to violate("Performance/SelectMap")
      items.select(&:paid?).map(&:city)
    RUBY

    expect(<<~RUBY).not_to violate("Performance/SelectMap")
      items.filter_map { |item| item.city if item.paid? }
    RUBY
  end

  it "Performance/Sum prefers sum over reduce" do
    expect(<<~RUBY).to violate("Performance/Sum")
      totals.reduce(:+)
    RUBY

    expect(<<~RUBY).not_to violate("Performance/Sum")
      totals.sum
    RUBY
  end

  it "Security/MarshalLoad avoids Marshal.load" do
    expect(<<~RUBY).to violate("Security/MarshalLoad")
      Marshal.load(payload)
    RUBY

    expect(<<~RUBY).not_to violate("Security/MarshalLoad")
      JSON.parse(payload)
    RUBY
  end

  it "Security/Open avoids Kernel#open with a variable" do
    expect(<<~RUBY).to violate("Security/Open")
      open(path)
    RUBY

    expect(<<~RUBY).not_to violate("Security/Open")
      File.open(path)
    RUBY
  end

  it "Lint/SuppressedException swallows no exception silently" do
    expect(<<~RUBY).to violate("Lint/SuppressedException")
      begin
        charge
      rescue PaymentError
      end
    RUBY

    expect(<<~RUBY).not_to violate("Lint/SuppressedException")
      begin
        charge
      rescue PaymentError => e
        report(e)
      end
    RUBY
  end

  it "Lint/UnusedBlockArgument marks unused block arguments with an underscore" do
    expect(<<~RUBY).to violate("Lint/UnusedBlockArgument")
      rooms.each { |id, room| book(room) }
    RUBY

    expect(<<~RUBY).not_to violate("Lint/UnusedBlockArgument")
      rooms.each { |_id, room| book(room) }
    RUBY
  end

  it "Lint/UnusedMethodArgument marks unused method arguments with an underscore" do
    expect(<<~RUBY).to violate("Lint/UnusedMethodArgument")
      def label(city)
        "Hotel"
      end
    RUBY

    expect(<<~RUBY).not_to violate("Lint/UnusedMethodArgument")
      def label(_city)
        "Hotel"
      end

      def price(currency:)
        1
      end
    RUBY
  end
end
