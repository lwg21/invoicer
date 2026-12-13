require "test_helper"

class BankAccountTest < ActiveSupport::TestCase
  test "requires an IBAN" do
    assert_not companies(:one).bank_accounts.new(name: "X").valid?
  end

  test "is labelled by name and IBAN, or IBAN alone when unnamed" do
    assert_equal "Main – DE00 1111", bank_accounts(:main).label
    assert_equal "DE00 9999", BankAccount.new(iban: "DE00 9999").label
  end

  test "editing or deleting an account leaves invoices unchanged" do
    bank_accounts(:main).update!(iban: "DE00 NEW")
    bank_accounts(:main).destroy
    assert_equal "DE00 1111", invoices(:draft).reload.bank_account_iban
    assert_equal "DE00 1111", invoices(:issued).reload.bank_account_iban
  end
end
