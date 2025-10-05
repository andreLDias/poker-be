Rails.application.routes.draw do
  # Players
  resources :players, only: [ :index, :create, :destroy, :show ]

  # Rooms
  resources :rooms, only: [ :index, :create, :show ] do
    member do
      post :join
      post :leave
      get :match_histories

      # Game related endpoints
      post :start
      post :action
      get :player_hand
      post :next_phase
      post :end
    end
  end
end
