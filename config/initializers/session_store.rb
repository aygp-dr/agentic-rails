# One session cookie per local checkout (Petshop.session_key says why).
Rails.application.config.session_store :cookie_store,
  key: Petshop.session_key(Rails.root, local: Rails.env.local?)
