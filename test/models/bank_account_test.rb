require "test_helper"

class BankAccountTest < ActiveSupport::TestCase
  test "requires details" do
    assert_not companies(:one).bank_accounts.new(name: "X").valid?
  end

  test "is labelled by name and details on one line, or details alone when unnamed" do
    assert_equal "Savings – Sort code: 12-34-56 Account: 2222", bank_accounts(:savings).label
    assert_equal "Account 9999", BankAccount.new(details: "Account 9999").label
  end

  test "editing or deleting an account leaves invoices unchanged" do
    bank_accounts(:main).update!(details: "Changed")
    bank_accounts(:main).destroy
    assert_equal "IBAN: DE00 1111 BIC: MAINDEXX", invoices(:draft).reload.bank_account_details
    assert_equal "IBAN: DE00 1111 BIC: MAINDEXX", invoices(:issued).reload.bank_account_details
  end
end
