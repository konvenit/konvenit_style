require "spec_helper"

RSpec.describe "rails/rubocop.yml" do
  let(:config_path) { File.expand_path("../../rails/rubocop.yml", __dir__) }

  it "names only cops the bundled rubocop gems know" do
    expect { RuboCop::ConfigLoader.load_file(config_path) }.not_to raise_error
  end
end
