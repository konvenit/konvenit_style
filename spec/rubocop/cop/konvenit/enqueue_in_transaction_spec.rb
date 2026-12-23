require "spec_helper"

RSpec.describe RuboCop::Cop::Konvenit::EnqueueInTransaction, :config do
  it "registers an offense for a job enqueued inside a transaction" do
    expect_offense(<<~RUBY)
      ActiveRecord::Base.transaction do
        order.save!
        ProcessOrderJob.perform_later(order.id)
                        ^^^^^^^^^^^^^ Enqueue after the transaction: the job can start before the commit.
      end
    RUBY
  end

  it "registers an offense for a delayed job" do
    expect_offense(<<~RUBY)
      transaction do
        ProcessOrderJob.set(wait: 1.minute).perform_later(id) if paid?
                                            ^^^^^^^^^^^^^ Enqueue after the transaction: the job can start before the commit.
      end
    RUBY
  end

  it "registers an offense for a Sidekiq worker" do
    expect_offense(<<~RUBY)
      Order.transaction { OrderWorker.perform_async(id) }
                                      ^^^^^^^^^^^^^ Enqueue after the transaction: the job can start before the commit.
    RUBY
  end

  it "registers an offense for a mail" do
    expect_offense(<<~RUBY)
      Order.transaction do
        orders.each { |order| OrderMailer.confirmation(order.id).deliver_later }
                                                                 ^^^^^^^^^^^^^ Enqueue after the transaction: the job can start before the commit.
      end
    RUBY
  end

  it "registers an offense inside with_lock, which opens a transaction" do
    expect_offense(<<~RUBY)
      order.with_lock do
        ProcessOrderJob.perform_later(order.id)
                        ^^^^^^^^^^^^^ Enqueue after the transaction: the job can start before the commit.
      end
    RUBY
  end

  it "accepts a job enqueued after the transaction" do
    expect_no_offenses(<<~RUBY)
      Order.transaction { order.save! }
      ProcessOrderJob.perform_later(order.id)
    RUBY
  end

  it "accepts a job in an after_commit block inside the transaction" do
    expect_no_offenses(<<~RUBY)
      Order.transaction do |transaction|
        transaction.after_commit { ProcessOrderJob.perform_later(order.id) }
        ActiveRecord.after_all_transactions_commit { ProcessOrderJob.perform_later(order.id) }
      end
    RUBY
  end

  it "registers an offense in a transaction opened after the commit" do
    expect_offense(<<~RUBY)
      transaction.after_commit do
        Order.transaction { ProcessOrderJob.perform_later(order.id) }
                                            ^^^^^^^^^^^^^ Enqueue after the transaction: the job can start before the commit.
      end
    RUBY
  end
end
