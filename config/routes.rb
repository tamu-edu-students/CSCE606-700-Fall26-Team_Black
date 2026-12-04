Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: "users/registrations"
  }

  devise_scope :user do
    authenticated :user do
      root to: "dashboard#index", as: :authenticated_root
    end

    unauthenticated do
      root to: "devise/sessions#new", as: :unauthenticated_root
    end
  end
  
  resources :projects do
    resources :memberships, only: [ :create, :update, :destroy ]
    resources :bugs
  end

  resources :bugs, only: [] do
    resources :comments, only: [:create]
  end

end
