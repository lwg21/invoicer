require "test_helper"

class InvoicesHelperTest < ActionView::TestCase
  test "formats EUR the German way" do
    assert_equal "1 234,50 €", format_money(1234.5, "eur")
  end

  test "formats USD" do
    assert_equal "$1,234.50", format_money(1234.5, "usd")
  end

  test "formats CAD with a code to tell it apart from USD" do
    assert_equal "$1,234.50 CAD", format_money(1234.5, "cad")
  end
end
