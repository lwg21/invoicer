class BankAccountsController < ApplicationController
  def create
    Current.user.company.bank_accounts.create(bank_account_params)
    redirect_to edit_company_path(Current.user.company)
  end

  def update
    find_bank_account.update(bank_account_params)
    redirect_to edit_company_path(Current.user.company)
  end

  def destroy
    find_bank_account.destroy
    redirect_to edit_company_path(Current.user.company)
  end

  private

  def find_bank_account
    Current.user.company.bank_accounts.find(params[:id])
  end

  def bank_account_params
    params.require(:bank_account).permit(:name, :iban, :bic)
  end
end
