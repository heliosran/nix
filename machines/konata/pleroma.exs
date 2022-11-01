import Config

config :pleroma, Pleroma.Web.Endpoint,
  url: [host: "toot.0upti.me", scheme: "https", port: 443],
  http: [ip: {127, 0, 0, 1}, port: 4000]

config :pleroma, :http_security,
  sts: true

config :pleroma, :instance,
  name: "Zero Uptime",
  description: "K900's personal server",
  email: "me@0upti.me",
  notify_email: "noreply@0upti.me",
  limit: 5000,
  registrations_open: false,
  public: false

config :pleroma, :media_proxy,
  enabled: false

config :pleroma, Pleroma.Repo,
  adapter: Ecto.Adapters.Postgres,
    socket_dir: "/run/postgresql",
    database: "pleroma",
    pool_size: 10,
    prepare: :named,
    parameters: [
      plan_cache_mode: "force_custom_plan"
    ]

config :pleroma, :database, rum_enabled: false
config :pleroma, :instance, static_dir: "/var/lib/pleroma/static"
config :pleroma, Pleroma.Uploaders.Local, uploads: "/var/lib/pleroma/uploads"
config :pleroma, configurable_from_database: false

config :web_push_encryption, :vapid_details,
  subject: "mailto:me@0upti.me"

config :pleroma, :shout,
  enabled: false

config :pleroma, :restrict_unauthenticated,
  timelines:  %{local: false, federated: true},
  profiles:   %{local: false, remote: false},
  activities: %{local: false, remote: false}

config :pleroma, :frontend_configurations,
  pleroma_fe: %{redirectRootNoLogin: "/main/public"}
