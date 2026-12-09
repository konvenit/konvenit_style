require "rubocop"

Dir[File.expand_path("../rubocop/cop/konvenit/*.rb", __dir__)].sort.each { |cop| require cop }
