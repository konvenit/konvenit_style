require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::TimeStub, :config do
  it "registers an offense for stubbing Time" do
    expect_offense(<<~RUBY)
      allow(Time).to receive(:now).and_return(noon)
      ^^^^^^^^^^^ Freeze or travel the clock (`freeze_time`, `travel_to` or Timecop) instead of stubbing `Time`.
    RUBY
  end

  it "registers an offense for expecting a message on Date" do
    expect_offense(<<~RUBY)
      expect(Date).to receive(:today)
      ^^^^^^^^^^^^ Freeze or travel the clock (`freeze_time`, `travel_to` or Timecop) instead of stubbing `Date`.
    RUBY
  end

  it "registers an offense for the old stub syntax" do
    expect_offense(<<~RUBY)
      DateTime.stub(:now).and_return(noon)
      ^^^^^^^^^^^^^^^^^^^ Freeze or travel the clock (`freeze_time`, `travel_to` or Timecop) instead of stubbing `DateTime`.
    RUBY
  end

  it "accepts expectations on Time values and travelling the clock" do
    expect_no_offenses(<<~RUBY)
      travel_to(Time.zone.local(2025, 3, 1)) do
        expect(Time.current).to eq(noon)
      end
    RUBY
  end
end
