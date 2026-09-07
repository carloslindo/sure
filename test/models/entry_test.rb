require "test_helper"

class EntryTest < ActiveSupport::TestCase
  include EntriesTestHelper

  test "chronological ordering uses id as final tie breaker" do
    account = accounts(:depository)
    timestamp = Time.zone.parse("2026-05-05 12:00:00")

    entries = 3.times.map do |index|
      create_transaction(
        account: account,
        name: "Same timestamp transaction #{index}",
        date: Date.new(2026, 5, 5),
        created_at: timestamp,
        updated_at: timestamp
      )
    end

    entry_ids = entries.map(&:id)

    assert_equal entry_ids.sort, Entry.where(id: entry_ids).chronological.pluck(:id)
    assert_equal entry_ids.sort.reverse, Entry.where(id: entry_ids).reverse_chronological.pluck(:id)
  end

  test "suppress_and_destroy remembers an Enable Banking deletion" do
    account = accounts(:depository)
    entry = create_transaction(
      account: account,
      external_id: "enable_banking_deleted_tx",
      source: "enable_banking"
    )

    assert_difference "ProviderTransactionSuppression.count", 1 do
      entry.suppress_and_destroy!
    end

    assert_not Entry.exists?(entry.id)
    suppression = account.provider_transaction_suppressions.find_by!(
      source: "enable_banking",
      external_id: "enable_banking_deleted_tx"
    )
    assert suppression.content_fingerprint.present?
  end

  test "suppress_and_destroy does not suppress non-Enable Banking entries" do
    entry = create_transaction(
      account: accounts(:depository),
      external_id: "simplefin_deleted_tx",
      source: "simplefin"
    )

    assert_no_difference "ProviderTransactionSuppression.count" do
      entry.suppress_and_destroy!
    end
  end

  test "bulk_update! touches the assigned category's last_used_at" do
    entry = create_transaction(account: accounts(:depository))
    category = categories(:income)
    assert_nil category.last_used_at

    Entry.where(id: entry.id).bulk_update!({ category_id: category.id })

    assert_not_nil category.reload.last_used_at
  end
end
