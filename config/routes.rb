require 'sidekiq/web'

Rails.application.routes.draw do
  locales = I18n.available_locales.map(&:to_s).join('|')
  locale_pattern = /#{locales}/

  get 'up' => 'rails/health#show', as: :rails_health_check
  get 'manifest' => 'rails/pwa#manifest', as: :pwa_manifest
  get 'service-worker' => 'rails/pwa#service_worker', as: :pwa_service_worker

  mount Sidekiq::Web   => '/sidekiq'

  scope '(:locale)', locale: locale_pattern do
    root 'dashboard#index'
    resources :clients
    resources :payment_methods, only: [] do
      collection do
        get :fields
      end
    end
    resources :reports, only: [] do
      collection do
        get :billed_clients
      end
    end
  end
end
