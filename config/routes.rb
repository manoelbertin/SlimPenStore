# config/routes.rb
Rails.application.routes.draw do
  # Autenticação via Devise
  devise_for :users

  # Raiz pública: vitrine/catálogo da SlimPen
  root to: "products#index"

  # Catálogo Público (Apenas leitura)
  resources :products, only: [:index, :show], param: :slug
  resources :categories, only: [:show], param: :slug

  # Área do Cliente / Minha Conta (Rotas RESTful limpas)
  namespace :account do
    root to: "profiles#show"
    resource :profile, only: [:show, :edit, :update]
    resource :password, only: [:edit, :update]
    resources :orders, only: [:index, :show]
    # Apenas o usuário autenticado gerencia seus próprios endereços
    resources :addresses do
      member do
        patch :set_default
      end
    end
  end

  # Fluxo Transacional de Compra
  resource :cart, only: [:show, :destroy] do
    post "items/:product_id", to: "cart_items#create", as: :add_item
    delete "items/:product_id", to: "cart_items#destroy", as: :remove_item
    patch "items/:product_id", to: "cart_items#update", as: :update_item
  end

  resources :checkouts, only: [:new, :create, :show]

  # Painel Administrativo (Protegido por Pundit / role: :admin)
  namespace :admin do
    root to: "dashboard#index"
    resources :categories
    resources :orders, only: [:index, :show, :update]
    resources :users, only: [:index, :show, :edit, :update]
    resources :products do
      member do
        delete :purge_image # rota para remoção de imagens
      end
    end
  end

  # Health check nativo do Rails 7.1+/8.0 para deploy/load balancers
  get "up" => "rails/health#show", as: :rails_health_check
end
