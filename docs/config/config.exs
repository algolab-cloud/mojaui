# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :moja_ui_docs,
  namespace: MojaUIDocs,
  generators: [timestamp_type: :utc_datetime],
  # The link in the header; without it the site shows none.
  repository_url: "https://github.com/algolab-cloud/mojaui"

# Configure the endpoint
config :moja_ui_docs, MojaUIDocsWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: MojaUIDocsWeb.ErrorHTML, json: MojaUIDocsWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: MojaUIDocs.PubSub,
  live_view: [signing_salt: "1uT73rcE"]

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.25.4",
  moja_ui_docs: [
    args:
      ~w(js/app.js js/echarts.js js/rich_text.js js/emoji.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    # deps (Hex packages), the repository's js/node_modules (UI SDK, pinned in
    # js/package.json) and the build path (colocated hooks).
    env: %{
      "NODE_PATH" =>
        Enum.join(
          [
            Path.expand("../deps", __DIR__),
            Path.expand("../../js/node_modules", __DIR__),
            Mix.Project.build_path()
          ],
          ":"
        )
    }
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.3.0",
  moja_ui_docs: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
