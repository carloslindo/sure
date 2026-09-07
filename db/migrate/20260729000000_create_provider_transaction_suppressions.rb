class CreateProviderTransactionSuppressions < ActiveRecord::Migration[8.1]
  def change
    create_table :provider_transaction_suppressions, id: :uuid do |t|
      t.references :account, null: false, foreign_key: { on_delete: :cascade }, type: :uuid
      t.string :source, null: false
      t.string :external_id, null: false
      t.string :content_fingerprint

      t.timestamps
    end

    add_index :provider_transaction_suppressions,
              [ :account_id, :source, :external_id ],
              unique: true,
              name: "idx_provider_transaction_suppressions_unique"

    add_index :provider_transaction_suppressions,
              [ :account_id, :source, :content_fingerprint ],
              name: "idx_provider_transaction_suppressions_fingerprint",
              where: "content_fingerprint IS NOT NULL"
  end
end
