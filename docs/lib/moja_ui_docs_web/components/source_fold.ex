defmodule MojaUIDocsWeb.SourceFold do
  @moduledoc """
  Source code that starts folded: its first lines, fading out, and a "View code"
  button. The rest comes from the server when it is asked for, so a page with
  many examples does not carry the source of them all.

      <.live_component module={SourceFold} id="code-basic" code={@code} name="Basic" />
  """
  use Phoenix.LiveComponent
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUIDocsWeb.DocComponents, only: [source: 1]

  @shown 4

  @impl true
  def mount(socket), do: {:ok, assign(socket, open: false, lang: "elixir", file: nil)}

  @impl true
  def update(assigns, socket) do
    lines = assigns.code |> String.trim_trailing() |> String.split("\n")

    {:ok,
     socket
     |> assign(assigns)
     |> assign(:short?, length(lines) <= @shown + 2)
     |> assign(:start, lines |> Enum.take(@shown) |> Enum.join("\n"))}
  end

  @impl true
  def handle_event("toggle", _params, socket), do: {:noreply, update(socket, :open, &(!&1))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} data-source-fold class="relative overflow-hidden rounded-b-xl bg-muted/60">
      <%!-- While folded, the first lines only hint at the code: the button tells what is
           there. One element holds both, so the button is never moved and keeps the focus. --%>
      <div
        id={"#{@id}-body"}
        aria-hidden={folded?(assigns) && "true"}
        inert={folded?(assigns)}
        class={folded?(assigns) && "h-28 overflow-hidden"}
      >
        <.source
          :if={!folded?(assigns)}
          id={"#{@id}-source"}
          code={@code}
          lang={@lang}
          title={@file}
          line_numbers
          class="rounded-none bg-transparent [&_pre]:max-h-112 [&_pre]:overflow-y-auto"
        />
        <.source
          :if={folded?(assigns)}
          id={"#{@id}-start"}
          code={@start}
          lang={@lang}
          line_numbers
          class="rounded-none bg-transparent [&_[data-code-block-copy]]:hidden [&_pre]:overflow-hidden"
        />
      </div>
      <div
        :if={!@short?}
        id={"#{@id}-foot"}
        class={[
          "flex justify-center",
          if(@open,
            do: "border-t py-2",
            else: "absolute inset-0 items-center bg-linear-to-t from-background/90 to-transparent"
          )
        ]}
      >
        <.button
          id={"#{@id}-toggle"}
          variant="outline"
          size="sm"
          class="dark:bg-background dark:hover:bg-accent"
          phx-click="toggle"
          phx-target={@myself}
          aria-expanded={to_string(@open)}
          aria-label={toggle_label(@open, @name)}
        >
          {if @open, do: dgettext("docs", "Hide code"), else: dgettext("docs", "View code")}
        </.button>
      </div>
    </div>
    """
  end

  defp folded?(%{open: open, short?: short?}), do: not open and not short?

  defp toggle_label(true, name), do: dgettext("docs", "Hide code") <> ": " <> name
  defp toggle_label(false, name), do: dgettext("docs", "View code") <> ": " <> name
end
