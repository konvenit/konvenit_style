# Runs one cop with the settings from rails/rubocop.yml, also when it is disabled there, like `--only`.
module RuleCheck
  CONFIG_PATH = File.expand_path("../../rails/rubocop.yml", __dir__)

  def self.shared_config
    @shared_config ||= RuboCop::ConfigLoader.merge_with_default(
      RuboCop::ConfigLoader.load_file(CONFIG_PATH), CONFIG_PATH
    )
  end

  def self.config_enabling(cop_name)
    settings = shared_config[cop_name].merge("Enabled" => true)
    all_cops = shared_config["AllCops"].merge("TargetRailsVersion" => 8.1)
    RuboCop::Config.new(shared_config.to_h.merge("AllCops" => all_cops, cop_name => settings), CONFIG_PATH)
  end

  def self.offenses(cop_name, code, path)
    config = config_enabling(cop_name)
    cop = RuboCop::Cop::Registry.global.find_by_cop_name(cop_name).new(config)
    source = RuboCop::ProcessedSource.new(code, 3.4, File.expand_path(path), parser_engine: :parser_prism)
    raise ArgumentError, "Invalid Ruby in the example for #{cop_name}" unless source.valid_syntax?

    source.config = config
    source.registry = RuboCop::Cop::Registry.global
    RuboCop::Cop::Team.new([cop], config, raise_error: true).investigate(source).offenses
  end
end

RSpec::Matchers.define :violate do |cop_name|
  chain(:in_file) { |path| @path = path }

  match { |code| RuleCheck.offenses(cop_name, code, @path || "app/models/booking.rb").any? }

  failure_message { |code| "expected #{cop_name} to report:\n#{code}" }
  failure_message_when_negated { |code| "expected #{cop_name} to accept:\n#{code}" }
end
