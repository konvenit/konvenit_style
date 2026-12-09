require "spec_helper"

RSpec.describe "rails/rubocop.yml" do
  let(:config_path) { File.expand_path("../../rails/rubocop.yml", __dir__) }

  it "names only cops the bundled rubocop gems know" do
    expect { RuboCop::ConfigLoader.load_file(config_path) }.not_to raise_error
  end

  it "lists every disabled cop in the README changed lines workflow" do
    disabled_cops = YAML.load_file(config_path).select { |_name, settings| settings.is_a?(Hash) && settings["Enabled"] == false }.keys
    readme = File.read(File.expand_path("../../README.md", __dir__))
    workflow_cops = readme[/--only (\S+)\n/, 1].split(",")

    expect(workflow_cops).to match_array(disabled_cops)
  end
end
