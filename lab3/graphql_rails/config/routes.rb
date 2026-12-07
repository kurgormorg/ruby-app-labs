Rails.application.routes.draw do
  resources :resorts, :apartments, only: [:index, :show]
  match '/graphql', to: 'graphql#execute', via: [:get, :post]
  mount GraphiQL::Rails::Engine, at: '/graphiql', graphql_path: '/graphql' if Rails.env.development?
end
