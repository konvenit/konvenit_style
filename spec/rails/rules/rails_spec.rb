require "spec_helper"

RSpec.describe "Rails rules" do
  it "Rails/EnvironmentVariableAccess reads configuration through ConfigHelper" do
    expect(<<~RUBY).to violate("Rails/EnvironmentVariableAccess")
      ENV["API_URL"]
    RUBY

    expect(<<~RUBY).not_to violate("Rails/EnvironmentVariableAccess")
      Konvenit::ConfigHelper.env_or_constant("API_URL")
    RUBY
  end

  it "Rails/HttpStatus prefers symbolic status codes" do
    expect(<<~RUBY).to violate("Rails/HttpStatus").in_file("app/controllers/bookings_controller.rb")
      head 404
    RUBY

    expect(<<~RUBY).not_to violate("Rails/HttpStatus").in_file("app/controllers/bookings_controller.rb")
      head :not_found
    RUBY
  end

  it "Rails/Output logs instead of printing" do
    expect(<<~RUBY).to violate("Rails/Output")
      puts "confirmed"
    RUBY

    expect(<<~RUBY).not_to violate("Rails/Output")
      Rails.logger.info "confirmed"
    RUBY
  end

  it "Rails/OutputSafety avoids html_safe" do
    expect(<<~RUBY).to violate("Rails/OutputSafety")
      title.html_safe
    RUBY

    expect(<<~RUBY).not_to violate("Rails/OutputSafety")
      sanitize(title)
    RUBY
  end

  it "Rails/ThreeStateBooleanColumn gives boolean columns a default and null: false" do
    expect(<<~RUBY).to violate("Rails/ThreeStateBooleanColumn").in_file("db/migrate/20260101000000_create_bookings.rb")
      create_table :bookings do |t|
        t.boolean :paid
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/ThreeStateBooleanColumn").in_file("db/migrate/20260101000000_create_bookings.rb")
      create_table :bookings do |t|
        t.boolean :paid, default: false, null: false
      end
    RUBY
  end

  it "Rails/WhereNotWithMultipleConditions passes one attribute to where.not" do
    expect(<<~RUBY).to violate("Rails/WhereNotWithMultipleConditions")
      Booking.where.not(paid: true, city: "Berlin")
    RUBY

    expect(<<~RUBY).not_to violate("Rails/WhereNotWithMultipleConditions")
      Booking.where.not(paid: true).where.not(city: "Berlin")
    RUBY
  end

  it "Rails/Date prefers Date.current" do
    expect(<<~RUBY).to violate("Rails/Date")
      Date.today
    RUBY

    expect(<<~RUBY).not_to violate("Rails/Date")
      Date.current
    RUBY
  end

  it "Rails/TimeZone prefers Time.current" do
    expect(<<~RUBY).to violate("Rails/TimeZone")
      Time.now
    RUBY

    expect(<<~RUBY).not_to violate("Rails/TimeZone")
      Time.current
    RUBY
  end

  it "Rails/HasManyOrHasOneDependent specifies dependent on has_many" do
    expect(<<~RUBY).to violate("Rails/HasManyOrHasOneDependent")
      class Booking < ApplicationRecord
        has_many :items
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/HasManyOrHasOneDependent")
      class Booking < ApplicationRecord
        has_many :items, dependent: :destroy
      end
    RUBY
  end

  it "Rails/PluckId prefers ids" do
    expect(<<~RUBY).to violate("Rails/PluckId")
      Booking.pluck(:id)
    RUBY

    expect(<<~RUBY).not_to violate("Rails/PluckId")
      Booking.ids
    RUBY
  end
end
