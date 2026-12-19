# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :host,
  generators: [timestamp_type: :utc_datetime]

# Configure the endpoint
config :host, HostWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: HostWeb.ErrorHTML, json: HostWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Host.PubSub,
  live_view: [signing_salt: "haZO48rS"]

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure esbuild (the version is required)
#
# Proof M0-02: the host has no package.json and no node_modules. Packages are
# found through NODE_PATH only:
#   * deps/ - where Hex packages land (moja_ui will be found here);
#   * ../.. (proofs/deps-js/) - stand-in for deps/ in this proof: a `path:`
#     dependency is not copied into deps/, so fake_pkg is found in its parent
#     directory instead (see docs/decisions/M0-02-js-through-deps.md);
#   * the build path - phoenix-colocated (colocated hooks and JS).
node_path = [
  Path.expand("../deps", __DIR__),
  Path.expand("../..", __DIR__),
  Mix.Project.build_path()
]

config :esbuild,
  version: "0.25.4",
  # "/": app.js imports ./moja_ui.js, which holds one import line per widget
  # (the form the installer writes).
  host: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => node_path}
  ],
  # "/colocated": no moja_ui.js; the imports travel inside the component files
  # as Phoenix.LiveView.ColocatedJS.
  host_colocated: [
    args:
      ~w(js/app_colocated.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => node_path}
  ],
  # "/split": esbuild code splitting, loaded with <script type="module">.
  host_split: [
    args:
      ~w(js/app_split.js --bundle --splitting --format=esm --target=es2022 --outdir=../priv/static/assets/split --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => node_path}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.3.0",
  host: [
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
