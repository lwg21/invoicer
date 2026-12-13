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
end
