require "spec_helper"

RSpec.describe "Layout rules" do
  it "Layout/LineLength limits lines to 120 characters" do
    expect("x = \"#{'a' * 120}\"\n").to violate("Layout/LineLength")
    expect("x = \"#{'a' * 100}\"\n").not_to violate("Layout/LineLength")
  end

  it "Layout/HashAlignment aligns hash values in a table" do
    expect(<<~RUBY).to violate("Layout/HashAlignment")
      booking = {
        id: 1,
        city: "Berlin"
      }
    RUBY

    expect(<<~RUBY).not_to violate("Layout/HashAlignment")
      booking = {
        id:   1,
        city: "Berlin"
      }
    RUBY
  end

  it "Layout/CommentIndentation aligns comments with the code" do
    expect(<<~RUBY).to violate("Layout/CommentIndentation")
      def total
          # net
        1
      end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/CommentIndentation")
      def total
        # net
        1
      end
    RUBY
  end

  it "Layout/ElseAlignment aligns else with if" do
    expect(<<~RUBY).to violate("Layout/ElseAlignment")
      if paid
        1
        else
        2
      end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/ElseAlignment")
      if paid
        1
      else
        2
      end
    RUBY
  end

  it "Layout/EndAlignment aligns end with the keyword" do
    expect(<<~RUBY).to violate("Layout/EndAlignment")
      if paid
        1
        end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/EndAlignment")
      if paid
        1
      end
    RUBY
  end

  it "Layout/EndOfLine requires Unix line endings" do
    expect("a = 1\r\nb = 2\r\n").to violate("Layout/EndOfLine")
    expect("a = 1\nb = 2\n").not_to violate("Layout/EndOfLine")
  end

  it "Layout/EmptyLineAfterMagicComment separates the magic comment from the code" do
    expect(<<~RUBY).to violate("Layout/EmptyLineAfterMagicComment")
      # frozen_string_literal: true
      class Booking; end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/EmptyLineAfterMagicComment")
      # frozen_string_literal: true

      class Booking; end
    RUBY
  end

  it "Layout/EmptyLinesAroundBlockBody keeps block bodies free of outer empty lines" do
    expect(<<~RUBY).to violate("Layout/EmptyLinesAroundBlockBody")
      items.each do |item|

        item.save!
      end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/EmptyLinesAroundBlockBody")
      items.each do |item|
        item.save!
      end
    RUBY
  end

  it "Layout/EmptyLinesAroundClassBody keeps class bodies free of outer empty lines" do
    expect(<<~RUBY).to violate("Layout/EmptyLinesAroundClassBody")
      class Booking

        def total; end
      end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/EmptyLinesAroundClassBody")
      class Booking
        def total; end
      end
    RUBY
  end

  it "Layout/EmptyLinesAroundMethodBody keeps method bodies free of outer empty lines" do
    expect(<<~RUBY).to violate("Layout/EmptyLinesAroundMethodBody")
      def total

        1
      end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/EmptyLinesAroundMethodBody")
      def total
        1
      end
    RUBY
  end

  it "Layout/EmptyLinesAroundModuleBody keeps module bodies free of outer empty lines" do
    expect(<<~RUBY).to violate("Layout/EmptyLinesAroundModuleBody")
      module Bookings

        LIMIT = 1
      end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/EmptyLinesAroundModuleBody")
      module Bookings
        LIMIT = 1
      end
    RUBY
  end

  it "Layout/IndentationWidth indents with two spaces" do
    expect(<<~RUBY).to violate("Layout/IndentationWidth")
      def total
          1
      end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/IndentationWidth")
      def total
        1
      end
    RUBY
  end

  it "Layout/CaseIndentation aligns when with case" do
    expect(<<~RUBY).to violate("Layout/CaseIndentation")
      case state
        when :open then 1
      end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/CaseIndentation")
      case state
      when :open then 1
      end
    RUBY
  end

  it "Layout/IndentationConsistency indents one level the same way" do
    expect(<<~RUBY).to violate("Layout/IndentationConsistency")
      def total
        a = 1
          a + 1
      end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/IndentationConsistency")
      def total
        a = 1
        a + 1
      end
    RUBY
  end

  it "Layout/LeadingCommentSpace puts a space after the hash sign" do
    expect(<<~RUBY).to violate("Layout/LeadingCommentSpace")
      #net total
    RUBY

    expect(<<~RUBY).not_to violate("Layout/LeadingCommentSpace")
      # net total
    RUBY
  end

  it "Layout/SpaceAfterColon puts a space after a colon" do
    expect(<<~RUBY).to violate("Layout/SpaceAfterColon")
      { id:1 }
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceAfterColon")
      { id: 1 }
    RUBY
  end

  it "Layout/SpaceAfterComma puts a space after a comma" do
    expect(<<~RUBY).to violate("Layout/SpaceAfterComma")
      [1,2]
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceAfterComma")
      [1, 2]
    RUBY
  end

  it "Layout/SpaceAfterSemicolon puts a space after a semicolon" do
    expect(<<~RUBY).to violate("Layout/SpaceAfterSemicolon")
      a = 1;b = 2
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceAfterSemicolon")
      a = 1; b = 2
    RUBY
  end

  it "Layout/SpaceAroundEqualsInParameterDefault puts spaces around a parameter default" do
    expect(<<~RUBY).to violate("Layout/SpaceAroundEqualsInParameterDefault")
      def total(tax=1); end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceAroundEqualsInParameterDefault")
      def total(tax = 1); end
    RUBY
  end

  it "Layout/SpaceAroundKeyword puts spaces around keywords" do
    expect(<<~RUBY).to violate("Layout/SpaceAroundKeyword")
      total = if(paid) then 1 else 2 end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceAroundKeyword")
      total = if (paid) then 1 else 2 end
    RUBY
  end

  it "Layout/SpaceAroundOperators puts spaces around operators" do
    expect(<<~RUBY).to violate("Layout/SpaceAroundOperators")
      total = 1+2
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceAroundOperators")
      total = 1 + 2
    RUBY
  end

  it "Layout/SpaceBeforeComment puts a space before a trailing comment" do
    expect(<<~RUBY).to violate("Layout/SpaceBeforeComment")
      total = 1# net
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceBeforeComment")
      total = 1 # net
    RUBY
  end

  it "Layout/SpaceBeforeFirstArg puts one space before the first argument" do
    expect(<<~RUBY).to violate("Layout/SpaceBeforeFirstArg")
      notify  user
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceBeforeFirstArg")
      notify user
    RUBY
  end

  it "Layout/SpaceBeforeBlockBraces puts a space before a block brace" do
    expect(<<~RUBY).to violate("Layout/SpaceBeforeBlockBraces")
      items.map{ |item| item.id }
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceBeforeBlockBraces")
      items.map { |item| item.id }
    RUBY
  end

  it "Layout/SpaceInsideBlockBraces puts spaces inside block braces" do
    expect(<<~RUBY).to violate("Layout/SpaceInsideBlockBraces")
      items.map {|item| item.id}
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceInsideBlockBraces")
      items.map { |item| item.id }
    RUBY
  end

  it "Layout/SpaceInsideHashLiteralBraces puts spaces inside hash braces" do
    expect(<<~RUBY).to violate("Layout/SpaceInsideHashLiteralBraces")
      {id: 1}
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceInsideHashLiteralBraces")
      { id: 1 }
    RUBY
  end

  it "Layout/SpaceInsideParens puts no spaces inside parentheses" do
    expect(<<~RUBY).to violate("Layout/SpaceInsideParens")
      notify( user )
    RUBY

    expect(<<~RUBY).not_to violate("Layout/SpaceInsideParens")
      notify(user)
    RUBY
  end

  it "Layout/IndentationStyle indents with spaces, not tabs" do
    expect("def total\n\t1\nend\n").to violate("Layout/IndentationStyle")
    expect("def total\n  1\nend\n").not_to violate("Layout/IndentationStyle")
  end

  it "Layout/TrailingEmptyLines ends the file with one newline" do
    expect("total = 1\n\n\n").to violate("Layout/TrailingEmptyLines")
    expect("total = 1\n").not_to violate("Layout/TrailingEmptyLines")
  end

  it "Layout/TrailingWhitespace allows no trailing whitespace" do
    expect("total = 1  \n").to violate("Layout/TrailingWhitespace")
    expect("total = 1\n").not_to violate("Layout/TrailingWhitespace")
  end

  it "Layout/ClassStructure puts constants first and class methods before instance methods" do
    expect(<<~RUBY).to violate("Layout/ClassStructure")
      class Booking
        include Trackable
        STATES = %w[open paid].freeze
      end
    RUBY

    expect(<<~RUBY).not_to violate("Layout/ClassStructure")
      class Booking
        STATES = %w[open paid].freeze
        include Trackable
        attr_reader :city

        def self.recent; end

        def initialize; end

        def confirm; end
      end
    RUBY
  end

  it "Metrics/ClassLength limits a class to 100 lines" do
    expect("class Booking\n#{"  city\n" * 101}end\n").to violate("Metrics/ClassLength")
    expect("class Booking\n#{"  city\n" * 100}end\n").not_to violate("Metrics/ClassLength")
  end
end
