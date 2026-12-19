defmodule MojaUI.Host.Gettext do
  @moduledoc """
  Stand-in for a host application's Gettext backend.

  Registry components are written with `use Gettext, backend: MojaUI.Host.Gettext`
  and `dgettext("moja_ui", …)`. When a host installs a component, the installer
  rewrites this module name to the host's own backend (plan 5.5). The docs app
  compiles the registry in place, so it defines this placeholder and points it
  at the registry's translations.
  """
  use Gettext.Backend, otp_app: :moja_ui_docs, priv: "../priv/registry/gettext"
end
