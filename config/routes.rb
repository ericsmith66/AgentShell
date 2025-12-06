Rails.application.routes.draw do
  root "dashboard#index"
  get "/dashboard", to: "dashboard#index", as: :dashboard
  post "/greetings", to: "dashboard#create", as: :create_greeting
end
