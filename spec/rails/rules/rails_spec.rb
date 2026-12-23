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

  it "Rails/ApplicationJob inherits jobs from ApplicationJob" do
    expect(<<~RUBY).to violate("Rails/ApplicationJob")
      class BookingJob < ActiveJob::Base
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/ApplicationJob")
      class BookingJob < ApplicationJob
      end
    RUBY
  end

  it "Rails/ApplicationMailer inherits mailers from ApplicationMailer" do
    expect(<<~RUBY).to violate("Rails/ApplicationMailer")
      class BookingMailer < ActionMailer::Base
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/ApplicationMailer")
      class BookingMailer < ApplicationMailer
      end
    RUBY
  end

  it "Rails/ApplicationRecord inherits models from ApplicationRecord" do
    expect(<<~RUBY).to violate("Rails/ApplicationRecord")
      class Booking < ActiveRecord::Base
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/ApplicationRecord")
      class Booking < ApplicationRecord
      end
    RUBY
  end

  it "Rails/FilePath joins paths on Rails.root" do
    expect(<<~RUBY).to violate("Rails/FilePath")
      File.join(Rails.root, "spec", "users.csv")
    RUBY

    expect(<<~RUBY).not_to violate("Rails/FilePath")
      Rails.root.join("spec/users.csv")
    RUBY
  end

  it "Rails/HasAndBelongsToMany prefers has_many through" do
    expect(<<~RUBY).to violate("Rails/HasAndBelongsToMany")
      class Booking < ApplicationRecord
        has_and_belongs_to_many :rooms
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/HasAndBelongsToMany")
      class Booking < ApplicationRecord
        has_many :rooms, through: :room_bookings
      end
    RUBY
  end

  it "Rails/InverseOf names the inverse where Rails cannot infer it" do
    expect(<<~RUBY).to violate("Rails/InverseOf")
      class Booking < ApplicationRecord
        has_many :rooms, foreign_key: :stay_id
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/InverseOf")
      class Booking < ApplicationRecord
        has_many :rooms, foreign_key: :stay_id, inverse_of: :stay
      end
    RUBY
  end

  it "Rails/MailerName ends a mailer name with Mailer" do
    expect(<<~RUBY).to violate("Rails/MailerName").in_file("app/mailers/booking_mailer.rb")
      class Booking < ApplicationMailer
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/MailerName").in_file("app/mailers/booking_mailer.rb")
      class BookingMailer < ApplicationMailer
      end
    RUBY
  end

  it "Rails/MatchRoute uses match only for several HTTP methods" do
    expect(<<~RUBY).to violate("Rails/MatchRoute").in_file("config/routes.rb")
      Rails.application.routes.draw do
        match "bookings", to: "bookings#index", via: :get
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/MatchRoute").in_file("config/routes.rb")
      Rails.application.routes.draw do
        get "bookings", to: "bookings#index"
        match "bookings", to: "bookings#index", via: %i[get post]
      end
    RUBY
  end

  it "Rails/NegateInclude prefers exclude? over a negated include?" do
    expect(<<~RUBY).to violate("Rails/NegateInclude")
      !cities.include?("Berlin")
    RUBY

    expect(<<~RUBY).not_to violate("Rails/NegateInclude")
      cities.exclude?("Berlin")
    RUBY
  end

  it "Rails/NotNullColumn adds a required column in steps" do
    expect(<<~RUBY).to violate("Rails/NotNullColumn").in_file("db/migrate/20250101000000_add_city.rb")
      class AddCity < ActiveRecord::Migration[8.1]
        def change
          add_column :bookings, :city, :string, null: false
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/NotNullColumn").in_file("db/migrate/20250101000000_add_city.rb")
      class AddCity < ActiveRecord::Migration[8.1]
        def change
          add_column :bookings, :city, :string
        end
      end
    RUBY
  end

  it "Rails/OrderById orders by a date instead of the id" do
    expect(<<~RUBY).to violate("Rails/OrderById")
      Booking.order(:id)
    RUBY

    expect(<<~RUBY).not_to violate("Rails/OrderById")
      Booking.order(:created_at)
    RUBY
  end

  it "Rails/ReadWriteAttribute prefers self[] over read_attribute" do
    expect(<<~RUBY).to violate("Rails/ReadWriteAttribute")
      class Booking < ApplicationRecord
        def label
          read_attribute(:city)
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/ReadWriteAttribute")
      class Booking < ApplicationRecord
        def label
          self[:city]
        end
      end
    RUBY
  end

  it "Rails/SaveBang saves with a bang or checks the result" do
    expect(<<~RUBY).to violate("Rails/SaveBang")
      def confirm
        booking.save
        notify
      end
    RUBY

    expect(<<~RUBY).not_to violate("Rails/SaveBang")
      def confirm
        booking.save!
        notify if booking.save
        Tempfile.create("offer")
        notify
      end
    RUBY
  end

  it "Rails/SquishedSQLHeredocs squishes SQL heredocs" do
    expect(<<~RUBY).to violate("Rails/SquishedSQLHeredocs")
      Booking.find_by_sql(<<~SQL)
        SELECT * FROM bookings
      SQL
    RUBY

    expect(<<~RUBY).not_to violate("Rails/SquishedSQLHeredocs")
      Booking.find_by_sql(<<~SQL.squish)
        SELECT * FROM bookings
      SQL
    RUBY
  end

  it "Rails/StrongParametersExpect prefers params.expect" do
    expect(<<~RUBY).to violate("Rails/StrongParametersExpect").in_file("app/controllers/bookings_controller.rb")
      params.require(:booking).permit(:city)
    RUBY

    expect(<<~RUBY).not_to violate("Rails/StrongParametersExpect").in_file("app/controllers/bookings_controller.rb")
      params.expect(booking: [:city])
    RUBY
  end

  it "Rails/Validation prefers validates over validates_presence_of" do
    expect(<<~RUBY).to violate("Rails/Validation")
      validates_presence_of :city
    RUBY

    expect(<<~RUBY).not_to violate("Rails/Validation")
      validates :city, presence: true
    RUBY
  end
end
