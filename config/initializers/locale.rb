require 'i18n/backend/fallbacks'
I18n::Backend::Simple.include(I18n::Backend::Fallbacks)
I18n.available_locales = [ :'en-US', :'pt-BR' ]
I18n.fallbacks.map('pt-BR': :pt, 'en-US': :en)
I18n.default_locale = :'pt-BR'
