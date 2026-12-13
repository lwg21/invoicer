class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :safe_back_url

  private
    # Returns params[:back_url] only if it points to this app, nil otherwise.
    def safe_back_url
      url_from(params[:back_url])
    end
end
