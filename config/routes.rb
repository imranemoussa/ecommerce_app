Rails.application.routes.draw do
  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
  devise_for :users, controllers: {
    registrations: 'users/registrations'
  }
  root 'home#index'

  # Routes publiques
  resources :products, only: [:index, :show] do
    collection do
      get :search
    end
  end
  
  resources :categories, only: [:index, :show]
  
  # Routes de recherche
  get '/search', to: 'search#index'
  get '/search/suggestions', to: 'search#suggestions'
  
  # Routes du panier
  resource :cart, only: [:show] do
    member do
      patch :clear
    end
    collection do
      post :add_item
      delete :remove_item, path: 'remove_item/:product_id', as: :remove_item
      patch :update_item, path: 'update_item/:product_id', as: :update_item
    end
  end

  # Routes des commandes
  resources :orders, only: [:index, :show, :new, :create] do
    member do
      patch :cancel
    end
  end


  # Routes d'administration
  namespace :admin do
    root 'dashboard#index'
    
    resources :categories do
      resources :products, only: [:index]
    end
    
    resources :products do
      member do
        patch :toggle_active
        patch :toggle_featured
      end
      collection do
        get :export
      end
    end
    
    resources :orders, only: [:index, :show] do
      member do
        patch :update_status
      end
      collection do
        get :export
      end
    end
    
    resources :users, only: [:index, :show, :edit, :update] do
      member do
        patch :toggle_admin
      end
    end
  end
end
