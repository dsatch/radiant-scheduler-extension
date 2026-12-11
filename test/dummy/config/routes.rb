Rails.application.routes.draw do
  namespace :admin do
    resources :pages, only: [ :edit, :update ]
  end

  get "/:slug", to: "pages#show", as: :page
end
