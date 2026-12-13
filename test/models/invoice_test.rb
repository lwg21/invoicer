require "test_helper"

class InvoiceTest < ActiveSupport::TestCase
  test "defaults to EUR" do
    invoice = Invoice.create!(client: clients(:one), company: companies(:one))
    assert invoice.eur?
    assert_equal "EUR", invoice.currency_before_type_cast
  end

  test "accepts USD and CAD" do
    invoice = invoices(:draft)
    assert invoice.update(currency: "usd")
    assert invoice.reload.usd?
    assert invoice.update(currency: "cad")
    assert invoice.reload.cad?
  end

  test "rejects unknown currencies" do
    invoice = invoices(:draft)
    assert_not invoice.update(currency: "gbp")
    assert invoice.errors.of_kind?(:currency, :inclusion)
  end

  test "currency cannot change once issued" do
    invoice = invoices(:issued)
    assert_not invoice.update(currency: "usd")
    assert invoice.reload.eur?
  end

  test "issuing keeps the chosen currency" do
    invoice = invoices(:draft)
    invoice.update!(currency: "cad")
    invoice.issue!
    assert invoice.reload.issued?
    assert invoice.cad?
  end

  test "new invoices copy the company's first bank account" do
    invoice = Invoice.create!(client: clients(:one), company: companies(:one))
    assert_equal "IBAN: DE00 1111 BIC: MAINDEXX", invoice.bank_account_details
  end

  test "new invoices without any bank account have no bank details" do
    invoice = Invoice.create!(client: clients(:two), company: companies(:two).tap { |c| c.bank_accounts.destroy_all })
    assert_nil invoice.bank_account_details
  end

  test "bank details cannot change once issued" do
    invoice = invoices(:issued)
    invoice.use_bank_account(bank_accounts(:savings))
    assert_not invoice.save
    assert_equal "IBAN: DE00 1111 BIC: MAINDEXX", invoice.reload.bank_account_details
  end

  test "issuing keeps the copied bank details" do
    invoice = invoices(:draft)
    invoice.use_bank_account(bank_accounts(:savings))
    invoice.save!
    invoice.issue!
    assert_equal "Sort code: 12-34-56\nAccount: 2222", invoice.reload.bank_account_details
  end
end
