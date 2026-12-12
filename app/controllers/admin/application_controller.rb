# Base controller for the Administrate back office (/admin): admins only.
module Admin
  class ApplicationController < Administrate::ApplicationController
    include Administrate::Punditize

    before_action :authenticate_user!
    before_action :authenticate_admin

    rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

    private

    def authenticate_admin
      user_not_authorized unless current_user.admin?
    end

    def user_not_authorized
      redirect_to main_app.root_path, alert: t("authorization.not_authorized")
    end
  end
end
