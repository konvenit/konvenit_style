require "spec_helper"

RSpec.describe "rails/rubocop.yml" do
  let(:config_path) { File.expand_path("../../rails/rubocop.yml", __dir__) }

  it "names only cops the bundled rubocop gems know" do
    expect { RuboCop::ConfigLoader.load_file(config_path) }.not_to raise_error
  end

  it "lists every disabled cop in the README changed lines workflow" do
    config = YAML.load_file(config_path)
    disabled_cops = config.select { |_name, settings| settings.is_a?(Hash) && settings["Enabled"] == false }.keys
    readme = File.read(File.expand_path("../../README.md", __dir__))
    workflow_cops = readme[/--only (\S+)\n/, 1].split(",")

    expect(workflow_cops).to match_array(disabled_cops)
  end

  it "configures every Konvenit cop" do
    cops = RuboCop::Cop::Konvenit.constants.map { |name| RuboCop::Cop::Konvenit.const_get(name) }
                                 .select { |cop| cop < RuboCop::Cop::Base }.map(&:cop_name)

    expect(YAML.load_file(config_path).keys).to include(*cops)
  end

  it "has an example in spec/rails/rules for every cop" do
    cops = YAML.load_file(config_path).keys - %w[plugins require AllCops]
    examples = Dir[File.expand_path("rules/*_spec.rb", __dir__)].flat_map do |file|
      File.read(file).scan(/^  it "(\S+)/).flatten
    end

    expect(examples).to match_array(cops)
  end
end
