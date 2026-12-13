class Invoice < ApplicationRecord
  belongs_to :client
  belongs_to :company
  has_many :invoice_items, dependent: :destroy
  has_many :mentions, dependent: :destroy
  after_create :add_default_mentions

  CURRENCIES = { eur: "EUR", usd: "USD", cad: "CAD" }.freeze
  enum :currency, CURRENCIES, validate: true
  validate :payment_details_locked_once_issued
  before_validation :copy_first_bank_account, on: :create

  include Snapshotable
  set_snapshot_fields client: %i[details vat_number],
                      company: %i[details vat_number phone_number email_address jurisdiction]

  def total
    self.invoice_items.sum { |item| item.total_price }
  end

  # Copies the account's details: the invoice keeps no link to the account itself.
  def use_bank_account(account)
    self.bank_account_iban = account.iban
    self.bank_account_bic = account.bic
  end

  def issue!
    self.update(issued: true)
    self.assign_number!
    self.assign_date!
    self.take_snapshot!
  end

  # TEMP DEBUG
  def unissue!
    self.update(issued: false)
    self.update(number: nil, date: nil)
  end

  def reorder_items!
    invoice_items.order(position: :asc).each_with_index do |item, index|
      item.update(position: index + 1)
    end
  end

  private

  def assign_number!
    last_number = self.company.invoices.maximum(:number) || 0
    self.update(number: last_number + 1)
  end

  def assign_date!
    self.update(date: Date.today)
  end

  def payment_details_locked_once_issued
    return unless issued_in_database

    %i[currency bank_account_iban bank_account_bic].each do |attribute|
      errors.add(attribute, "can't be changed once the invoice is issued") if will_save_change_to_attribute?(attribute)
    end
  end

  def copy_first_bank_account
    account = company&.bank_accounts&.first
    use_bank_account(account) if account && bank_account_iban.blank?
  end

  def add_default_mentions
    company.mention_defaults.each do |default|
      self.mentions.create(text: default.text)
    end
  end
end
