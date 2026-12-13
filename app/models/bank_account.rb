class BankAccount < ApplicationRecord
  # Invoices copy an account's IBAN/BIC, so editing or deleting it never changes them.
  belongs_to :company

  validates :iban, presence: true

  def label
    [ name.presence, iban ].compact.join(" – ")
  end
end
