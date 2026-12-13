class BankAccount < ApplicationRecord
  # Invoices copy an account's details, so editing or deleting it never changes them.
  belongs_to :company

  validates :details, presence: true

  def label
    [ name.presence, details.to_s.squish.truncate(50) ].compact.join(" – ")
  end
end
