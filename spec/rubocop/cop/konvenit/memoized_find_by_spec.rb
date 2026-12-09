require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::MemoizedFindBy, :config do
  it "registers an offense for find_by memoized with ||=" do
    expect_offense(<<~RUBY)
      def supplier
        @supplier ||= Supplier.find_by(id: params[:supplier_id])
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Memoize `find_by` with `defined?`: `||=` queries again whenever it found nothing.
      end
    RUBY
  end

  it "registers an offense for a dynamic finder on a relation" do
    expect_offense(<<~RUBY)
      @contact ||= shop.contacts.find_by_email(email)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Memoize `find_by` with `defined?`: `||=` queries again whenever it found nothing.
    RUBY
  end

  it "accepts find_by! which never returns nil" do
    expect_no_offenses(<<~RUBY)
      @supplier ||= Supplier.find_by!(id: id)
    RUBY
  end

  it "accepts memoizing with defined?" do
    expect_no_offenses(<<~RUBY)
      def supplier
        return @supplier if defined?(@supplier)

        @supplier = Supplier.find_by(id: id)
      end
    RUBY
  end

  it "accepts find_by_sql which never returns nil" do
    expect_no_offenses(<<~RUBY)
      @rows ||= Supplier.find_by_sql(sql)
    RUBY
  end
end
