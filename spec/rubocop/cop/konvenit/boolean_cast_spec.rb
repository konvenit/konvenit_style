require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::BooleanCast, :config do
  it "registers an offense for ActiveRecord::Type::Boolean casting" do
    expect_offense(<<~RUBY)
      ActiveRecord::Type::Boolean.new.cast(value)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `to_bool`: it raises on a value it does not recognise, where `cast` returns `true`.
    RUBY
  end

  it "registers an offense for ActiveModel::Type::Boolean casting" do
    expect_offense(<<~RUBY)
      ::ActiveModel::Type::Boolean.new.cast(ENV["FLAG"])
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Use `to_bool`: it raises on a value it does not recognise, where `cast` returns `true`.
    RUBY
  end

  it "accepts to_bool" do
    expect_no_offenses(<<~RUBY)
      value.to_bool
    RUBY
  end
end
