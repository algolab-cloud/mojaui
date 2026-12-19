defmodule MojaUIDocs.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      MojaUIDocsWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:moja_ui_docs, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: MojaUIDocs.PubSub},
      # cn/1 and variants/2 read tw_merge's cache table; tw_merge has no
      # application callback, so the host starts it.
      TwMerge.Cache,
      # Start to serve requests, typically the last entry
      MojaUIDocsWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: MojaUIDocs.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    MojaUIDocsWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
