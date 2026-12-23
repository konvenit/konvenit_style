require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::ModelCreateInSpec, :config do
  let(:cop_config) { { "AllowedReceivers" => %w[FactoryBot Tempfile] } }

  it "registers an offense for Model.create" do
    expect_offense(<<~RUBY)
      let(:user) { User.create(name: "Ada") }
                   ^^^^^^^^^^^^^^^^^^^^^^^^ Build test data with a factory: `create(:model)` instead of `Model.create`.
    RUBY
  end

  it "registers an offense for a namespaced Model.create!" do
    expect_offense(<<~RUBY)
      Admin::City.create!(name: "Bonn")
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Build test data with a factory: `create(:model)` instead of `Model.create`.
    RUBY
  end

  it "accepts factories and allowed receivers" do
    expect_no_offenses(<<~RUBY)
      let(:user) { create(:user) }
      let(:admin) { FactoryBot.create(:user, :admin) }
      let(:file) { Tempfile.create("upload") }
    RUBY
  end
end
