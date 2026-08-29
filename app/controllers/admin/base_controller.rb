# app/controllers/admin/base_controller.rb
module Admin
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :ensure_admin!

    layout "application"

    private

    def ensure_admin!
      unless current_user&.respond_to?(:admin?) && current_user.admin?
        flash[:alert] = "Acesso restrito a administradores."
        redirect_to root_path
      end
    end
  end
end
