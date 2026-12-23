require "spec_helper"

RSpec.describe "RSpec and Capybara rules" do
  let(:path) { "spec/system/booking_spec.rb" }

  it "RSpec/Focus commits no focused examples" do
    expect(<<~RUBY).to violate("RSpec/Focus").in_file(path)
      fit "confirms" do
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/Focus").in_file(path)
      it "confirms" do
      end
    RUBY
  end

  it "RSpec/AnyInstance avoids allow_any_instance_of" do
    expect(<<~RUBY).to violate("RSpec/AnyInstance").in_file(path)
      allow_any_instance_of(Booking).to receive(:total)
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/AnyInstance").in_file(path)
      allow(booking).to receive(:total)
    RUBY
  end

  it "RSpec/ContextWording starts a context with when, with or without" do
    expect(<<~RUBY).to violate("RSpec/ContextWording").in_file(path)
      context "paid booking" do
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/ContextWording").in_file(path)
      context "when the booking is paid" do
      end
    RUBY
  end

  it "RSpec/ExampleWording uses the present tense" do
    expect(<<~RUBY).to violate("RSpec/ExampleWording").in_file(path)
      it "should confirm" do
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/ExampleWording").in_file(path)
      it "confirms" do
      end
    RUBY
  end

  it "RSpec/NamedSubject names the subject" do
    expect(<<~RUBY).to violate("RSpec/NamedSubject").in_file(path)
      RSpec.describe Booking do
        subject { described_class.new }

        it "is valid" do
          expect(subject.valid?).to be(true)
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/NamedSubject").in_file(path)
      RSpec.describe Booking do
        subject(:booking) { described_class.new }

        it "is valid" do
          expect(booking.valid?).to be(true)
        end
      end
    RUBY
  end

  it "RSpec/VerifiedDoubles prefers verifying doubles" do
    expect(<<~RUBY).to violate("RSpec/VerifiedDoubles").in_file(path)
      it "confirms" do
        double("Booking")
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/VerifiedDoubles").in_file(path)
      it "confirms" do
        instance_double(Booking)
      end
    RUBY
  end

  it "Capybara/RSpec/CurrentPathExpectation sets no expectation on current_path" do
    expect(<<~RUBY).to violate("Capybara/RSpec/CurrentPathExpectation").in_file(path)
      it "confirms" do
        expect(current_path).to eq("/bookings")
      end
    RUBY

    expect(<<~RUBY).not_to violate("Capybara/RSpec/CurrentPathExpectation").in_file(path)
      it "confirms" do
        expect(page).to have_text("Bookings")
      end
    RUBY
  end

  it "Capybara/RSpec/VisibilityMatcher prefers symbolic visibility" do
    expect(<<~RUBY).to violate("Capybara/RSpec/VisibilityMatcher").in_file(path)
      it "hides the note" do
        expect(page).to have_css(".note", visible: false)
      end
    RUBY

    expect(<<~RUBY).not_to violate("Capybara/RSpec/VisibilityMatcher").in_file(path)
      it "hides the note" do
        expect(page).to have_css(".note", visible: :hidden)
      end
    RUBY
  end

  it "RSpec/BeforeAfterAll avoids hooks that share state between examples" do
    expect(<<~RUBY).to violate("RSpec/BeforeAfterAll").in_file(path)
      before(:context) { create(:booking) }
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/BeforeAfterAll").in_file(path)
      before { create(:booking) }
    RUBY
  end
end
