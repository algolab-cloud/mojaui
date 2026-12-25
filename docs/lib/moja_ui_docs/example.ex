defmodule MojaUIDocs.Example do
  @moduledoc """
  The base of every registry example (`priv/registry/examples/<component>/<example>.ex`).

      defmodule MojaUI.Examples.DropdownMenu.Basic do
        use MojaUIDocs.Example
        import MojaUI.Components.DropdownMenu

        def title, do: dgettext("examples", "Basic")

        def render(assigns) do
          ~H\"\"\"
          <div>…</div>
          \"\"\"
        end
      end

  `use MojaUIDocs.Example` makes the module a `Phoenix.LiveComponent` with
  Gettext on `MojaUI.Host.Gettext` (so `dgettext("examples", …)` follows the
  page's locale), `cn/1`, `variants/2` and `JS`.

  Callbacks:

    * `title/0` (required): the example's name on its docs page, from
      `dgettext("examples", …)`.
    * `tick?/0` (optional, default `false`): when `true`, the example route
      sends the component `tick: n` once a second (`send_update/3`), so browser
      tests can check a widget that stays open across a server patch. The
      count is in `@tick` (`0` before the first tick).

    * `description/0` (optional): one or two sentences shown above the preview,
      from `dgettext("examples", …)`. An ordinary function, no `@impl`.
    * `full?/0` (optional, default `false`): when `true`, the preview has no
      padding (a sidebar, a full page). An ordinary function, no `@impl`.

  The module name follows the folder: `priv/registry/examples/dropdown_menu/basic.ex`
  is `MojaUI.Examples.DropdownMenu.Basic`. The docs app finds an example from
  its URL by that rule (`MojaUIDocs.Examples.module_for/2`), without reading
  `registry.json`.
  """

  @doc "The example's title, translated (domain `examples`)."
  @callback title() :: String.t()

  @doc "Whether the example route sends the component a tick every second."
  @callback tick?() :: boolean()

  @doc "One or two sentences above the preview, translated (domain `examples`)."
  @callback description() :: String.t() | nil

  @doc "Whether the preview is shown without padding."
  @callback full?() :: boolean()

  @optional_callbacks tick?: 0, description: 0, full?: 0

  @doc "The description of an example module, or `nil`."
  @spec description(module()) :: String.t() | nil
  def description(module) do
    if exported?(module, :description), do: module.description()
  end

  @doc "Whether an example module asks for a preview without padding."
  @spec full?(module()) :: boolean()
  def full?(module), do: exported?(module, :full?) and module.full?()

  defp exported?(module, fun),
    do: Code.ensure_loaded?(module) and function_exported?(module, fun, 0)

  defmacro __using__(_opts) do
    quote do
      @behaviour MojaUIDocs.Example
      use Phoenix.LiveComponent
      use Gettext, backend: MojaUI.Host.Gettext
      import MojaUI.CN
      alias Phoenix.LiveView.JS

      @doc false
      def __moja_example__, do: true

      @impl MojaUIDocs.Example
      def tick?, do: false

      @impl Phoenix.LiveComponent
      def mount(socket), do: {:ok, Phoenix.Component.assign(socket, :tick, 0)}

      defoverridable tick?: 0, mount: 1
    end
  end
end
