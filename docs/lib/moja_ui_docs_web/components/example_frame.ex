defmodule MojaUIDocsWeb.ExampleFrame do
  @moduledoc """
  One registry example as the pages show it: the live preview and, under it, its
  source, folded.
  """
  use Phoenix.Component

  @doc """
  The frame. `example` is an entry of `MojaUIDocs.ComponentPage.load/2`
  (`name`, `module`, `title`, `code`, `full?`).
  """
  attr :example, :map, required: true
  attr :query, :map, default: %{}, doc: "The page's query, for an example that patches the URL."
  attr :prefix, :string, default: "", doc: "Put before the ids, for examples of two components."
  attr :class, :any, default: nil

  def example_frame(assigns) do
    ~H"""
    <div class={["rounded-xl border", @class]} data-example-frame>
      <%!-- A block is a screen's width: no padding that would squeeze it. --%>
      <div class={[
        "flex min-h-72 items-center justify-center-safe max-sm:overflow-x-auto",
        if(@example.full?, do: "overflow-hidden rounded-t-xl", else: "p-4 sm:p-10")
      ]}>
        <.live_component
          :if={@example.module}
          module={@example.module}
          id={"#{@prefix}example-live-#{@example.name}"}
          query={@query}
        />
      </div>
      <div class="border-t">
        <.live_component
          module={MojaUIDocsWeb.SourceFold}
          id={"#{@prefix}code-#{@example.name}"}
          code={@example.code}
          name={@example.title}
        />
      </div>
    </div>
    """
  end
end
