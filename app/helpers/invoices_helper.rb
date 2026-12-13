module InvoicesHelper
  CURRENCY_FORMATS = {
    "eur" => { unit: "€", format: "%n %u", separator: ",", delimiter: " " },
    "usd" => { unit: "$", format: "%u%n", separator: ".", delimiter: "," },
    "cad" => { unit: "$", format: "%u%n CAD", separator: ".", delimiter: "," }
  }.freeze

  # currency is the enum key ("eur", "usd", "cad"), as returned by Invoice#currency.
  def format_money(amount, currency)
    number_to_currency(amount, **CURRENCY_FORMATS.fetch(currency.to_s))
  end

  def currency_options
    Invoice::CURRENCIES.map { |key, code| [ code, key ] }
  end
end
