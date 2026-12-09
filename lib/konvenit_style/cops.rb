require "rubocop"
require_relative "../rubocop/cop/konvenit/support/example_description"

Dir[File.expand_path("../rubocop/cop/konvenit/*.rb", __dir__)].sort.each { |cop| require cop }
