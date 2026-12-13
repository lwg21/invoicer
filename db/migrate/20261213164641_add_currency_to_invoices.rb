class AddCurrencyToInvoices < ActiveRecord::Migration[8.1]
  def change
    add_column :invoices, :currency, :string, null: false, default: "EUR"
  end
end
