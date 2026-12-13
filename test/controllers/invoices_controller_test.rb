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

  test "selecting a bank account copies its details onto a draft" do
    invoice = invoices(:draft)
    patch invoice_path(invoice), params: { invoice: { bank_account_id: bank_accounts(:savings).id } }
    assert_equal "Sort code: 12-34-56\nAccount: 2222", invoice.reload.bank_account_details

    get invoice_path(invoice)
    assert_includes response.body, "Sort code: 12-34-56"
  end

  test "cannot select another company's bank account" do
    invoice = invoices(:draft)
    patch invoice_path(invoice), params: { invoice: { bank_account_id: bank_accounts(:other_company).id } }
    assert_response :not_found
    assert_equal "IBAN: DE00 1111 BIC: MAINDEXX", invoice.reload.bank_account_details
  end
end
