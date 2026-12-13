require "test_helper"

class BankAccountsControllerTest < ActionDispatch::IntegrationTest
  setup do
    post session_path, params: { email_address: users(:one).email_address, password: "password" }
  end

  test "adds an account" do
    assert_difference -> { companies(:one).bank_accounts.count } do
      post company_bank_accounts_path(companies(:one)), params: { bank_account: { name: "New", details: "Account 4444" } }
    end
    assert_redirected_to edit_company_path(companies(:one))
  end

  test "updates an account" do
    patch bank_account_path(bank_accounts(:savings)), params: { bank_account: { details: "Account 5555" } }
    assert_equal "Account 5555", bank_accounts(:savings).reload.details
  end

  test "deletes an account" do
    assert_difference -> { BankAccount.count }, -1 do
      delete bank_account_path(bank_accounts(:savings))
    end
  end

  test "cannot touch another company's account" do
    delete bank_account_path(bank_accounts(:other_company))
    assert_response :not_found
    assert BankAccount.exists?(bank_accounts(:other_company).id)
  end

  test "company edit page lists accounts" do
    get edit_company_path(companies(:one))
    assert_response :success
    assert_includes response.body, "Sort code: 12-34-56"
  end
end
