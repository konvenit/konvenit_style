require "spec_helper"
require "tmpdir"

RSpec.describe "Rails rules" do
  it "Rails/EnvironmentVariableAccess reads configuration through ConfigHelper" do
    expect(<<~RUBY).to violate("Rails/EnvironmentVariableAccess")
      ENV["API_URL"]
    RUBY

    expect(<<~RUBY).not_to violate("Rails/EnvironmentVariableAccess").in_file("config/initializers/api.rb")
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

  it "Rails/Inquiry compares strings instead of using inquiry" do
    expect(<<~RUBY).to violate("Rails/Inquiry")
      "paid".inquiry
    RUBY

    expect(<<~RUBY).not_to violate("Rails/Inquiry")
      state == "paid"
    RUBY
  end

  it "Rails/SafeNavigation prefers safe navigation over try!" do
    expect(<<~RUBY).to violate("Rails/SafeNavigation")
      booking.try!(:city)
    RUBY

    expect(<<~RUBY).not_to violate("Rails/SafeNavigation")
      booking&.city
    RUBY
  end

  it "Rails/Pick prefers pick over pluck with first" do
    expect(<<~RUBY).to violate("Rails/Pick")
      Booking.pluck(:city).first
    RUBY

    expect(<<~RUBY).not_to violate("Rails/Pick")
      Booking.pick(:city)
    RUBY
  end

  it "Rails/WhereMissing prefers where.missing over a left join" do
    expect(<<~RUBY).to violate("Rails/WhereMissing")
      Booking.left_joins(:items).where(items: { id: nil })
    RUBY

    expect(<<~RUBY).not_to violate("Rails/WhereMissing")
      Booking.where.missing(:items)
    RUBY
  end

  it "Rails/WhereNot prefers where.not over a SQL string" do
    expect(<<~RUBY).to violate("Rails/WhereNot")
      Booking.where("city != ?", city)
    RUBY

    expect(<<~RUBY).not_to violate("Rails/WhereNot")
      Booking.where.not(city: city)
    RUBY
  end

  it "Rails/WhereRange prefers a range over comparisons in SQL" do
    expect(<<~RUBY).to violate("Rails/WhereRange")
      Booking.where("total >= ?", 18)
    RUBY

    expect(<<~RUBY).not_to violate("Rails/WhereRange")
      Booking.where(total: 18..)
    RUBY
  end

  it "Rails/FindEach loads records in batches" do
    expect(<<~RUBY).to violate("Rails/FindEach")
      Booking.all.each { |booking| booking.save! }
    RUBY

    expect(<<~RUBY).not_to violate("Rails/FindEach")
      Booking.find_each { |booking| booking.save! }
    RUBY
  end

  it "Rails/EnumSyntax passes the enum name as an argument" do
    expect(<<~RUBY).to violate("Rails/EnumSyntax")
      enum state: { open: 0 }
    RUBY

    expect(<<~RUBY).not_to violate("Rails/EnumSyntax")
      enum :state, { open: 0 }
    RUBY
  end

  it "Rails/EnumHash gives enum values explicit numbers" do
    expect(<<~RUBY).to violate("Rails/EnumHash")
      enum :state, [:open, :paid]
    RUBY

    expect(<<~RUBY).not_to violate("Rails/EnumHash")
      enum :state, { open: 0, paid: 1 }
    RUBY
  end

  it "Rails/RakeEnvironment loads the environment in a rake task" do
    expect(<<~RUBY).to violate("Rails/RakeEnvironment").in_file("lib/tasks/bookings.rake")
      task :backfill do
        Booking.count
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/RakeEnvironment").in_file("lib/tasks/bookings.rake")
      task backfill: :environment do
        Booking.count
      end
    RUBY
  end

  it "Rails/LexicallyScopedActionFilter names only actions of the same controller" do
    expect(<<~RUBY).to violate("Rails/LexicallyScopedActionFilter").in_file("app/controllers/bookings_controller.rb")
      class BookingsController < ApplicationController
        before_action :load_booking, only: :show
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/LexicallyScopedActionFilter").in_file("app/controllers/bookings_controller.rb")
      class BookingsController < ApplicationController
        before_action :load_booking, only: :show

        def show; end
      end
    RUBY
  end

  it "Rails/ReversibleMigration keeps migrations reversible" do
    expect(<<~RUBY).to violate("Rails/ReversibleMigration").in_file("db/migrate/20260101000000_drop_city.rb")
      class DropCity < ActiveRecord::Migration[8.1]
        def change
          remove_column :bookings, :city
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/ReversibleMigration").in_file("db/migrate/20260101000000_drop_city.rb")
      class DropCity < ActiveRecord::Migration[8.1]
        def change
          remove_column :bookings, :city, :string
        end
      end
    RUBY
  end

  it "Rails/UniqueValidationWithoutIndex backs a uniqueness validation with an index" do
    model = <<~RUBY
      class Booking < ApplicationRecord
        validates :number, uniqueness: true
      end
    RUBY

    with_schema('t.string "number"') { expect(model).to violate("Rails/UniqueValidationWithoutIndex") }
    with_schema(<<~RUBY) { expect(model).not_to violate("Rails/UniqueValidationWithoutIndex") }
      t.string "number"
      t.index ["number"], unique: true
    RUBY
  end

  def with_schema(columns)
    Dir.mktmpdir do |directory|
      Dir.mkdir("#{directory}/db")
      File.write("#{directory}/db/schema.rb", <<~RUBY)
        ActiveRecord::Schema[8.1].define(version: 1) do
          create_table "bookings" do |t|
            #{columns}
          end
        end
      RUBY
      RuboCop::Rails::SchemaLoader.reset!
      Dir.chdir(directory) { yield }
    end
  ensure
    RuboCop::Rails::SchemaLoader.reset!
  end
end
