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
      post :next_phase
    end
  end
end
