class CreateBankAccounts < ActiveRecord::Migration[8.1]
  def up
    create_table :bank_accounts do |t|
      t.references :company, null: false, foreign_key: true
      t.string :name
      t.string :iban
      t.string :bic
      t.timestamps
    end

    # Invoices hold their own copy of the bank details, chosen from bank_accounts.
    rename_column :invoices, :company_iban, :bank_account_iban
    rename_column :invoices, :company_bic, :bank_account_bic

    # Turn each company's IBAN/BIC into its first bank account.
    execute <<~SQL
      INSERT INTO bank_accounts (company_id, name, iban, bic, created_at, updated_at)
      SELECT id, 'Main account', iban, bic, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
      FROM companies
      WHERE COALESCE(iban, '') <> '' OR COALESCE(bic, '') <> ''
    SQL

    # Drafts had no copy yet (issued invoices already have their snapshot): copy it now.
    execute <<~SQL
      UPDATE invoices
      SET bank_account_iban = (SELECT iban FROM companies WHERE companies.id = invoices.company_id),
          bank_account_bic  = (SELECT bic  FROM companies WHERE companies.id = invoices.company_id)
      WHERE NOT issued
    SQL

    remove_column :companies, :iban
    remove_column :companies, :bic
  end

  def down
    add_column :companies, :iban, :string
    add_column :companies, :bic, :string

    execute <<~SQL
      UPDATE companies
      SET iban = (SELECT iban FROM bank_accounts WHERE bank_accounts.company_id = companies.id ORDER BY id LIMIT 1),
          bic  = (SELECT bic  FROM bank_accounts WHERE bank_accounts.company_id = companies.id ORDER BY id LIMIT 1)
    SQL

    # Drafts read the company's details again, so they need no copy.
    execute "UPDATE invoices SET bank_account_iban = NULL, bank_account_bic = NULL WHERE NOT issued"

    rename_column :invoices, :bank_account_bic, :company_bic
    rename_column :invoices, :bank_account_iban, :company_iban
    drop_table :bank_accounts
  end
end
