Rails.application.routes.draw do
  get '/health', to: 'health#check'
  get '/osm_routes', to: 'osm_routes#index'
  get    '/protected_areas',     to: 'protected_areas#index'
  get    '/protected_areas/:id', to: 'protected_areas#show'
  post   '/protected_areas',     to: 'protected_areas#create'
  patch  '/protected_areas/:id', to: 'protected_areas#update'
  delete '/protected_areas/:id', to: 'protected_areas#destroy'
  post '/recommendations', to: 'recommendations#create'

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  
  get "/routes", to: "hike_routes#index"
  get "/routes/map_pins", to: "hike_routes#map_pins" # MORA pre "/routes/:id" da se ne mapira kao :id
  get "/routes/:id", to: "hike_routes#show"
  get "/routes/:id/elevation", to: "hike_routes#elevation"
  get    "/routes/:id/waypoints", to: "hike_routes#waypoints"
  post   "/routes/:id/waypoints", to: "hike_routes#create_waypoint"
  delete "/routes/:id/waypoints/:waypoint_id", to: "hike_routes#destroy_waypoint"
  get "/my_routes", to: "hike_routes#my_routes"
  get "/nearby", to: "hike_routes#nearby"
  post "/new_route", to: "hike_routes#create"
  post "/routes/:id/update", to: "hike_routes#update"
  put "/routes/:id", to: "hike_routes#update"
  delete "/routes/:id", to: "hike_routes#destroy"
  patch "/routes/:id/feature", to: "hike_routes#feature"
  post "/routes/:id/like", to: "hike_routes#like"
  delete "/routes/:id/like", to: "hike_routes#unlike"
  post "/routes/:id/bookmark", to: "hike_routes#bookmark"
  delete "/routes/:id/bookmark", to: "hike_routes#unbookmark"
  get "/saved_routes", to: "hike_routes#saved_routes"

  # Authentication routes
  post "/auth/register", to: "auth#register"
  post "/auth/login", to: "auth#login"
  
  # User routes (show must be before /users/confirm/:token in matching - confirm is under confirm action)
  get "/users/confirm/:token", to: "users#confirm"
  get "/users/:id", to: "users#show", constraints: { id: /\d+/ }
  get "/users", to: "users#index"
  get "/user_data", to: "users#user_data"
  put "/user", to: "users#update"
  post "/add_point", to: "points#create"
  post "/users/:id/follow", to: "users#follow"
  delete "/users/:id/unfollow", to: "users#unfollow"
  post "/users/:id/block", to: "users#block"
  delete "/users/:id/block", to: "users#unblock"
  post "/reports", to: "reports#create"

  # App settings / feature flags
  get "/settings", to: "settings#index"
  patch "/admin/settings", to: "settings#update"

  # Admin moderacija
  namespace :admin do
    get "/reports", to: "reports#index"
    patch "/reports/:id", to: "reports#update"
    delete "/reports/:id/route", to: "reports#destroy_route"
  end
  post "/users/:id/request_deletion", to: "users#request_deletion"
  delete "/users/confirm_deletion", to: "users#confirm_deletion"
  
  # Route tracking
  post "/routes/start_new", to: "hike_routes#start_new"
  post "/routes/import_gpx", to: "hike_routes#import_gpx"
  post "/routes/track_point", to: "hike_routes#track_point"
  post "/routes/track_points_bulk", to: "hike_routes#track_points_bulk"
  post "/routes/:id/start_tracking", to: "hike_routes#start_tracking"
  post "/routes/:id/finalize", to: "hike_routes#finalize"
  

  post "/forgot-password", to: "users#forgot_password"
  post "/reset-password", to: "users#reset_password"
  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Root path ("/") — return 404 without RoutingError (API nema HTML homepage)
  get "/", to: "application#not_found"

  get "/online_users", to: "users#online"

  # Google Authentication
  post '/auth/google', to: 'sessions#google_auth'

  # ActionCable
  mount ActionCable.server => '/cable'

  # Catch-all: bot probes (WordPress, xmlrpc, etc.) and unknown paths return 404 without raising RoutingError
  match "*path", to: "application#not_found", via: :all
end
