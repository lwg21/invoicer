class Invoice < ApplicationRecord
  belongs_to :client
  belongs_to :company
  has_many :invoice_items, dependent: :destroy
  has_many :mentions, dependent: :destroy
  after_create :add_default_mentions

  CURRENCIES = { eur: "EUR", usd: "USD", cad: "CAD" }.freeze
  enum :currency, CURRENCIES, validate: true
  validate :currency_locked_once_issued

  include Snapshotable
  set_snapshot_fields client: %i[details vat_number],
                      company: %i[details vat_number phone_number email_address iban bic jurisdiction]

  def total
    self.invoice_items.sum { |item| item.total_price }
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

  def currency_locked_once_issued
    if will_save_change_to_currency? && issued_in_database
      errors.add(:currency, "can't be changed once the invoice is issued")
    end
  end

  def add_default_mentions
    company.mention_defaults.each do |default|
      self.mentions.create(text: default.text)
    end
  end
end
