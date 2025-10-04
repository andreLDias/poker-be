Rails.application.routes.draw do
  # Players
  resources :players, only: [ :index, :create, :destroy, :show ]

  # Rooms
  resources :rooms, only: [ :index, :create, :show ] do
    member do
      post :join
      post :leave
      post :start
      get :player_hand
    end
  end

  # Games
  resources :games, only: [ :index, :create, :show ] do
    member do
      post :action
      post :next_phase
      post :end
    end
  end
end
