class ProviderTransactionSuppression < ApplicationRecord
  belongs_to :account

  validates :source, :external_id, presence: true
  validates :external_id, uniqueness: { scope: [ :account_id, :source ] }
end
