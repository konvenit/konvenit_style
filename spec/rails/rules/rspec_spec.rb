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

  it "RSpec/Be allows no bare be matcher" do
    expect(<<~RUBY).to violate("RSpec/Be").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        it { expect(total).to be }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/Be").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        it { expect(total).to be_truthy }
      end
    RUBY
  end

  it "RSpec/EmptyLineAfterExample separates examples with an empty line" do
    expect(<<~RUBY).to violate("RSpec/EmptyLineAfterExample").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        it "adds" do
          add
        end
        it "removes" do
          remove
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/EmptyLineAfterExample").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        it "adds" do
          add
        end

        it "removes" do
          remove
        end
      end
    RUBY
  end

  it "RSpec/EmptyLineAfterExampleGroup separates contexts with an empty line" do
    expect(<<~RUBY).to violate("RSpec/EmptyLineAfterExampleGroup").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        context "when paid" do
        end
        context "when open" do
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/EmptyLineAfterExampleGroup").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        context "when paid" do
        end

        context "when open" do
        end
      end
    RUBY
  end

  it "RSpec/EmptyLineAfterFinalLet adds an empty line after the last let" do
    expect(<<~RUBY).to violate("RSpec/EmptyLineAfterFinalLet").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        let(:city) { "Berlin" }
        it { is_expected.to be_valid }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/EmptyLineAfterFinalLet").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        let(:city) { "Berlin" }

        it { is_expected.to be_valid }
      end
    RUBY
  end

  it "RSpec/EmptyLineAfterHook adds an empty line after a hook" do
    expect(<<~RUBY).to violate("RSpec/EmptyLineAfterHook").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        before { login }
        it { is_expected.to be_valid }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/EmptyLineAfterHook").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        before { login }

        it { is_expected.to be_valid }
      end
    RUBY
  end

  it "RSpec/EmptyLineAfterSubject adds an empty line after the subject" do
    expect(<<~RUBY).to violate("RSpec/EmptyLineAfterSubject").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        subject(:booking) { build(:booking) }
        let(:city) { "Berlin" }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/EmptyLineAfterSubject").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        subject(:booking) { build(:booking) }

        let(:city) { "Berlin" }
      end
    RUBY
  end

  it "RSpec/HookArgument omits :each in hooks" do
    expect(<<~RUBY).to violate("RSpec/HookArgument").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        before(:each) { login }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/HookArgument").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        before { login }
      end
    RUBY
  end

  it "RSpec/HooksBeforeExamples puts hooks above the examples" do
    expect(<<~RUBY).to violate("RSpec/HooksBeforeExamples").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        it { is_expected.to be_valid }

        before { login }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/HooksBeforeExamples").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        before { login }

        it { is_expected.to be_valid }
      end
    RUBY
  end

  it "RSpec/InstanceVariable prefers let over instance variables" do
    expect(<<~RUBY).to violate("RSpec/InstanceVariable").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        before { @city = "Berlin" }

        it { expect(@city).to eq("Berlin") }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/InstanceVariable").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        let(:city) { "Berlin" }

        it { expect(city).to eq("Berlin") }
      end
    RUBY
  end

  it "RSpec/LeadingSubject puts the subject first" do
    expect(<<~RUBY).to violate("RSpec/LeadingSubject").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        let(:city) { "Berlin" }

        subject(:booking) { build(:booking) }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/LeadingSubject").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        subject(:booking) { build(:booking) }

        let(:city) { "Berlin" }
      end
    RUBY
  end

  it "RSpec/LeakyConstantDeclaration stubs constants instead of defining them" do
    expect(<<~RUBY).to violate("RSpec/LeakyConstantDeclaration").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        LIMIT = 5
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/LeakyConstantDeclaration").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        before { stub_const("LIMIT", 5) }
      end
    RUBY
  end

  it "RSpec/LetBeforeExamples puts let above the examples" do
    expect(<<~RUBY).to violate("RSpec/LetBeforeExamples").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        it { is_expected.to be_valid }

        let(:city) { "Berlin" }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/LetBeforeExamples").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        let(:city) { "Berlin" }

        it { is_expected.to be_valid }
      end
    RUBY
  end

  it "RSpec/MultipleExpectations checks one thing per example" do
    expect(<<~RUBY).to violate("RSpec/MultipleExpectations").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        it "books" do
          expect(city).to eq("Berlin")
          expect(rooms).to eq(2)
        end
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/MultipleExpectations").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        it "books a city" do
          expect(city).to eq("Berlin")
        end

        it "books rooms in a city", :aggregate_failures do
          expect(city).to eq("Berlin")
          expect(rooms).to eq(2)
        end
      end
    RUBY
  end

  it "RSpec/PredicateMatcher prefers predicate matchers" do
    expect(<<~RUBY).to violate("RSpec/PredicateMatcher").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        it { expect(user.admin?).to be(true) }
      end
    RUBY

    expect(<<~RUBY).to violate("RSpec/PredicateMatcher").in_file("spec/system/booking_spec.rb")
      RSpec.describe "Booking" do
        it { expect(page.has_text?("Welcome")).to be true }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/PredicateMatcher").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        it { expect(user).to be_admin }
      end
    RUBY
  end

  it "RSpec/ScatteredLet keeps let definitions together" do
    expect(<<~RUBY).to violate("RSpec/ScatteredLet").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        let(:city) { "Berlin" }

        before { login }

        let(:rooms) { 2 }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/ScatteredLet").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        let(:city) { "Berlin" }
        let(:rooms) { 2 }

        before { login }
      end
    RUBY
  end

  it "RSpec/SubjectStub stubs no methods on the subject" do
    expect(<<~RUBY).to violate("RSpec/SubjectStub").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        subject(:booking) { build(:booking) }

        before { allow(booking).to receive(:paid?) }
      end
    RUBY

    expect(<<~RUBY).not_to violate("RSpec/SubjectStub").in_file("spec/models/booking_spec.rb")
      RSpec.describe Booking do
        subject(:booking) { build(:booking, :paid) }

        before { allow(gateway).to receive(:charge) }
      end
    RUBY
  end

  it "Capybara/RedundantWithinFind needs no find inside within" do
    expect(<<~RUBY).to violate("Capybara/RedundantWithinFind").in_file("spec/system/booking_spec.rb")
      within find("[data-testid='card']") do
        click_button "Confirm"
      end
    RUBY

    expect(<<~RUBY).not_to violate("Capybara/RedundantWithinFind").in_file("spec/system/booking_spec.rb")
      within "[data-testid='card']" do
        click_button "Confirm"
      end
    RUBY
  end

  it "Capybara/SpecificActions prefers click_button over find and click" do
    expect(<<~RUBY).to violate("Capybara/SpecificActions").in_file("spec/system/booking_spec.rb")
      find("button").click
    RUBY

    expect(<<~RUBY).not_to violate("Capybara/SpecificActions").in_file("spec/system/booking_spec.rb")
      click_button "Confirm"
    RUBY
  end

  it "Capybara/SpecificFinders prefers find_by_id over an id selector" do
    expect(<<~RUBY).to violate("Capybara/SpecificFinders").in_file("spec/system/booking_spec.rb")
      find("#city")
    RUBY

    expect(<<~RUBY).not_to violate("Capybara/SpecificFinders").in_file("spec/system/booking_spec.rb")
      find_by_id("city")
    RUBY
  end

  it "Capybara/RSpec/HaveSelector prefers have_css over have_selector" do
    expect(<<~RUBY).to violate("Capybara/RSpec/HaveSelector").in_file("spec/system/booking_spec.rb")
      expect(page).to have_selector("div.notice")
    RUBY

    expect(<<~RUBY).not_to violate("Capybara/RSpec/HaveSelector").in_file("spec/system/booking_spec.rb")
      expect(page).to have_css("div.notice")
    RUBY
  end

  it "Capybara/RSpec/NegationMatcher prefers have_no matchers" do
    expect(<<~RUBY).to violate("Capybara/RSpec/NegationMatcher").in_file("spec/system/booking_spec.rb")
      expect(page).not_to have_text("Error")
    RUBY

    expect(<<~RUBY).not_to violate("Capybara/RSpec/NegationMatcher").in_file("spec/system/booking_spec.rb")
      expect(page).to have_no_text("Error")
    RUBY
  end

  it "Capybara/RSpec/SpecificMatcher prefers have_button over a CSS matcher" do
    expect(<<~RUBY).to violate("Capybara/RSpec/SpecificMatcher").in_file("spec/system/booking_spec.rb")
      expect(page).to have_css("button")
    RUBY

    expect(<<~RUBY).not_to violate("Capybara/RSpec/SpecificMatcher").in_file("spec/system/booking_spec.rb")
      expect(page).to have_button("Confirm")
    RUBY
  end
end
