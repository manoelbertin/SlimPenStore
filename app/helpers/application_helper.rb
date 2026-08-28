# app/helpers/application_helper.rb
module ApplicationHelper
  include Pagy::Frontend

  # Helper para renderizar a barra de paginação estilizada em Tailwind CSS
  def render_pagy_pagination(pagy)
    return if pagy.pages <= 1

    render partial: "shared/pagy_nav", locals: { pagy: pagy }
  end
end
