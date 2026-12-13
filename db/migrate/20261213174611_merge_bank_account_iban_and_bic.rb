# Bank details are free text, since not every account uses IBAN/BIC.
class MergeBankAccountIbanAndBic < ActiveRecord::Migration[8.1]
  # Same text the invoice used to print, so issued invoices look unchanged.
  MERGED = "'IBAN: ' || COALESCE(%{iban}, '') || ' BIC: ' || COALESCE(%{bic}, '')"

  def up
    add_column :bank_accounts, :details, :text
    add_column :invoices, :bank_account_details, :text

    execute "UPDATE bank_accounts SET details = #{format(MERGED, iban: 'iban', bic: 'bic')}"
    execute <<~SQL
      UPDATE invoices
      SET bank_account_details = #{format(MERGED, iban: 'bank_account_iban', bic: 'bank_account_bic')}
      WHERE COALESCE(bank_account_iban, '') <> '' OR COALESCE(bank_account_bic, '') <> ''
    SQL

    remove_column :bank_accounts, :iban
    remove_column :bank_accounts, :bic
    remove_column :invoices, :bank_account_iban
    remove_column :invoices, :bank_account_bic
  end

  # Free text can't be split back reliably: it all goes into the IBAN column.
  def down
    add_column :bank_accounts, :iban, :string
    add_column :bank_accounts, :bic, :string
    add_column :invoices, :bank_account_iban, :string
    add_column :invoices, :bank_account_bic, :string

    execute "UPDATE bank_accounts SET iban = details"
    execute "UPDATE invoices SET bank_account_iban = bank_account_details"

    remove_column :bank_accounts, :details
    remove_column :invoices, :bank_account_details
  end
end
