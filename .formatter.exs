# Used by "mix format"
[
  import_deps: [:phoenix],
  plugins: [Phoenix.LiveView.HTMLFormatter],
  inputs:
    Enum.flat_map(
      [
        "{mix,.formatter}.exs",
        "{config,lib,dev_lib,test}/**/*.{heex,ex,exs}",
        "priv/registry/{components,examples}/**/*.{heex,ex}"
      ],
      &Path.wildcard(&1, match_dot: true)
    ) -- Path.wildcard("test/fixtures/**/*.{heex,ex,exs}")
]
