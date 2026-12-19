defmodule Containers.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ContainersWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:containers, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Containers.PubSub},
      # Start a worker by calling: Containers.Worker.start_link(arg)
      # {Containers.Worker, arg},
      # Start to serve requests, typically the last entry
      ContainersWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Containers.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ContainersWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
