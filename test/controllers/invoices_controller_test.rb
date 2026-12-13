require "test_helper"

class InvoicesControllerTest < ActionDispatch::IntegrationTest
  setup do
    post session_path, params: { email_address: users(:one).email_address, password: "password" }
  end

  test "changes the currency of a draft and shows amounts in it" do
    invoice = invoices(:draft)
    patch invoice_path(invoice), params: { invoice: { currency: "usd" } }
    assert_redirected_to invoice_path(invoice)
    assert invoice.reload.usd?

    get invoice_path(invoice)
    assert_response :success
    assert_includes response.body, "Rechnungsbetrag: $2,469.00"
  end

  test "does not change the currency of an issued invoice" do
    invoice = invoices(:issued)
    patch invoice_path(invoice), params: { invoice: { currency: "cad" } }
    assert_redirected_to invoice_path(invoice)
    assert invoice.reload.eur?
  end
end
