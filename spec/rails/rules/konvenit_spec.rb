require "spec_helper"

RSpec.describe "Konvenit rules" do
  it "Konvenit/CommentLength limits comments to two lines" do
    expect(<<~RUBY).to violate("Konvenit/CommentLength")
      # one
      # two
      # three
      total = 1
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/CommentLength")
      # one
      # two
      total = 1
    RUBY
  end

  it "Konvenit/TicketReferenceComment names no tickets in comments" do
    expect(<<~RUBY).to violate("Konvenit/TicketReferenceComment")
      # See MP-12345
      total = 1
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/TicketReferenceComment")
      # Net total
      total = 1
    RUBY
  end

  it "Konvenit/TodoComment allows no TODO comments" do
    expect(<<~RUBY).to violate("Konvenit/TodoComment")
      # TODO: add the tax
      total = 1
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/TodoComment")
      # Without tax
      total = 1
    RUBY
  end

  it "Konvenit/BooleanCast prefers to_bool" do
    expect(<<~RUBY).to violate("Konvenit/BooleanCast")
      ActiveRecord::Type::Boolean.new.cast(value)
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/BooleanCast")
      value.to_bool
    RUBY
  end

  it "Konvenit/DeliverNow prefers deliver_later outside of jobs" do
    expect(<<~RUBY).to violate("Konvenit/DeliverNow")
      BookingMailer.confirmation(1).deliver_now
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/DeliverNow").in_file("app/jobs/booking_job.rb")
      BookingMailer.confirmation(1).deliver_now
    RUBY
  end

  it "Konvenit/HelperMethod allows only current_user as a controller helper" do
    expect(<<~RUBY).to violate("Konvenit/HelperMethod").in_file("app/controllers/bookings_controller.rb")
      class BookingsController
        helper_method :total
      end
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/HelperMethod").in_file("app/controllers/bookings_controller.rb")
      class BookingsController
        helper_method :current_user
      end
    RUBY
  end

  it "Konvenit/Sleep allows no sleep in jobs" do
    expect(<<~RUBY).to violate("Konvenit/Sleep").in_file("app/jobs/booking_job.rb")
      sleep 1
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/Sleep").in_file("app/jobs/booking_job.rb")
      self.class.set(wait: 1.second).perform_later
    RUBY
  end

  it "Konvenit/StartsWithAlias prefers start_with?" do
    expect(<<~RUBY).to violate("Konvenit/StartsWithAlias")
      city.starts_with?("Ber")
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/StartsWithAlias")
      city.start_with?("Ber")
    RUBY
  end

  it "Konvenit/UnrestrictedPermit permits no open hash" do
    expect(<<~RUBY).to violate("Konvenit/UnrestrictedPermit").in_file("app/controllers/bookings_controller.rb")
      params.require(:booking).permit(metadata: {})
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/UnrestrictedPermit").in_file("app/controllers/bookings_controller.rb")
      params.require(:booking).permit(metadata: [:city])
    RUBY
  end

  it "Konvenit/MemoizedFindBy memoizes find_by with defined?" do
    expect(<<~RUBY).to violate("Konvenit/MemoizedFindBy")
      def booking
        @booking ||= Booking.find_by(city: "Berlin")
      end
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/MemoizedFindBy")
      def booking
        return @booking if defined?(@booking)

        @booking = Booking.find_by(city: "Berlin")
      end
    RUBY
  end

  it "Konvenit/CacheExpiry gives every cache entry an expiry" do
    expect(<<~RUBY).to violate("Konvenit/CacheExpiry")
      Rails.cache.fetch("ranking") { rank }
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/CacheExpiry")
      Rails.cache.fetch("ranking", expires_in: 1.hour) { rank }
    RUBY
  end

  it "Konvenit/EnqueueInTransaction enqueues jobs after the transaction" do
    expect(<<~RUBY).to violate("Konvenit/EnqueueInTransaction")
      Booking.transaction do
        booking.save!
        BookingJob.perform_later(booking.id)
      end
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/EnqueueInTransaction")
      Booking.transaction { booking.save! }
      BookingJob.perform_later(booking.id)
    RUBY
  end

  it "Konvenit/MailerPathHelper links with url helpers in mailers" do
    expect(<<~RUBY).to violate("Konvenit/MailerPathHelper").in_file("app/mailers/booking_mailer.rb")
      @link = booking_path(booking)
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/MailerPathHelper").in_file("app/mailers/booking_mailer.rb")
      prepend_view_path "app/views/mails"
      @link = booking_url(booking)
    RUBY
  end

  it "Konvenit/RepeatedRegexp extracts a repeated regex to a constant" do
    expect(<<~'RUBY').to violate("Konvenit/RepeatedRegexp")
      zip.match?(/\A\d{5}\z/)
      other_zip.match?(/\A\d{5}\z/)
    RUBY

    expect(<<~'RUBY').not_to violate("Konvenit/RepeatedRegexp")
      ZIP = /\A\d{5}\z/
      zip.match?(ZIP)
      other_zip.match?(ZIP)
    RUBY
  end

  it "Konvenit/UnauthorizedController authorizes in every controller" do
    expect(<<~RUBY).to violate("Konvenit/UnauthorizedController").in_file("app/controllers/bookings_controller.rb")
      class BookingsController < ApplicationController
        def index; end
      end
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/UnauthorizedController").in_file("app/controllers/bookings_controller.rb")
      class BookingsController < ApplicationController
        authorize_resource :booking

        def index; end
      end
    RUBY
  end

  it "Konvenit/UnsafeRedirect checks a redirect target with url_from" do
    expect(<<~RUBY).to violate("Konvenit/UnsafeRedirect").in_file("app/controllers/bookings_controller.rb")
      redirect_to params[:return_to]
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/UnsafeRedirect").in_file("app/controllers/bookings_controller.rb")
      redirect_to url_from(params[:return_to]) || root_path
    RUBY
  end

  it "Konvenit/UnpairedBangMethod needs a counterpart for a bang method" do
    expect(<<~RUBY).to violate("Konvenit/UnpairedBangMethod")
      class Booking
        def confirm!; end
      end
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/UnpairedBangMethod")
      class Booking
        def confirm; end
        def confirm!; end
      end
    RUBY
  end

  it "Konvenit/ConditionalExampleDescription moves conditions into a context" do
    expect(<<~RUBY).to violate("Konvenit/ConditionalExampleDescription").in_file("spec/models/booking_spec.rb")
      it "confirms if paid" do
      end
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/ConditionalExampleDescription").in_file("spec/models/booking_spec.rb")
      it "confirms" do
      end
    RUBY
  end

  it "Konvenit/ControllerSpec allows no controller specs" do
    expect(<<~RUBY).to violate("Konvenit/ControllerSpec").in_file("spec/controllers/bookings_controller_spec.rb")
      RSpec.describe BookingsController do
      end
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/ControllerSpec").in_file("spec/requests/bookings_spec.rb")
      RSpec.describe BookingsController do
      end
    RUBY
  end

  it "Konvenit/ExampleDescriptionLength limits descriptions to 60 characters" do
    expect("it \"#{'a' * 61}\" do\nend\n").to violate("Konvenit/ExampleDescriptionLength").in_file("spec/models/booking_spec.rb")
    expect("it \"#{'a' * 60}\" do\nend\n").not_to violate("Konvenit/ExampleDescriptionLength").in_file("spec/models/booking_spec.rb")
  end

  it "Konvenit/IteratedExamples generates no examples in a loop" do
    expect(<<~'RUBY').to violate("Konvenit/IteratedExamples").in_file("spec/models/booking_spec.rb")
      [1, 2].each do |number|
        it "adds #{number}" do
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/IteratedExamples").in_file("spec/models/booking_spec.rb")
      it "adds one" do
      end
    RUBY
  end

  it "Konvenit/ModelCreateInSpec creates records with factories" do
    expect(<<~RUBY).to violate("Konvenit/ModelCreateInSpec").in_file("spec/models/booking_spec.rb")
      Booking.create(city: "Berlin")
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/ModelCreateInSpec").in_file("spec/models/booking_spec.rb")
      create(:booking, city: "Berlin")
    RUBY
  end

  it "Konvenit/TimeStub freezes the clock instead of stubbing it" do
    expect(<<~RUBY).to violate("Konvenit/TimeStub").in_file("spec/models/booking_spec.rb")
      allow(Time).to receive(:now)
    RUBY

    expect(<<~RUBY).not_to violate("Konvenit/TimeStub").in_file("spec/models/booking_spec.rb")
      freeze_time
    RUBY
  end
end
