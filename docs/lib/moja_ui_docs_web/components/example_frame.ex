defmodule MojaUIDocsWeb.ExampleFrame do
  @moduledoc """
  One registry example as the pages show it: the live preview and, under it, its
  source, folded.
  """
  use Phoenix.Component

  @doc """
  The frame. `example` is an entry of `MojaUIDocs.ComponentPage.load/2`
  (`name`, `module`, `title`, `code`, `go`, `full?`). With `go`, the Go code is
  there as well, and the page's `code_switch` says which one shows.
  """
  attr :example, :map, required: true
  attr :query, :map, default: %{}, doc: "The page's query, for an example that patches the URL."
  attr :page, :string, required: true, doc: "The page's path, for an example that navigates."
  attr :prefix, :string, default: "", doc: "Put before the ids, for examples of two components."
  attr :go, :boolean, default: false, doc: "Whether the page has a `code_switch`."
  attr :class, :any, default: nil

  def example_frame(assigns) do
    assigns = assign(assigns, :go, if(assigns.go, do: assigns.example[:go]))

    ~H"""
    <div class={["rounded-xl border", @class]} data-example-frame>
      <%!-- A block is a screen's width: no padding that would squeeze it. --%>
      <div
        id={"#{@prefix}preview-#{@example.name}"}
        phx-hook=".Reach"
        class={[
          "flex min-h-72 items-center justify-center-safe max-sm:overflow-x-auto",
          if(@example.full?, do: "overflow-hidden rounded-t-xl", else: "p-4 sm:p-10")
        ]}
      >
        <.live_component
          :if={@example.module}
          module={@example.module}
          id={"#{@prefix}example-live-#{@example.name}"}
          query={@query}
          this_page={@page}
          next_page={@page}
        />
      </div>
      <div class="border-t" data-edition={@go && "liveview"}>
        <.live_component
          module={MojaUIDocsWeb.SourceFold}
          id={"#{@prefix}code-#{@example.name}"}
          code={@example.code}
          name={@example.title}
          file={@example.name <> ".ex"}
        />
      </div>
      <div :if={@go} class="border-t" data-edition="go">
        <.live_component
          module={MojaUIDocsWeb.SourceFold}
          id={"#{@prefix}go-#{@example.name}"}
          code={@go}
          lang="templ"
          name={@example.title}
          file={@example.name <> ".templ"}
        />
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Reach">
      // A preview too wide for a phone scrolls. If nothing in it takes the focus,
      // it takes it itself; one that does not scroll is no stop for the Tab key.
      const FOCUS = 'a[href],button:not([disabled]),input,select,textarea,[tabindex="0"]';
      export default {
        mounted() {
          this.check = () => {
            const box = this.el;
            const alone = box.scrollWidth > box.clientWidth && !box.querySelector(FOCUS);
            if (alone === (box.getAttribute("tabindex") === "0")) return;
            if (alone) this.js().setAttribute(box, "tabindex", "0");
            else this.js().removeAttribute(box, "tabindex");
          };
          this.sizes = new ResizeObserver(this.check);
          this.sizes.observe(this.el);
          if (this.el.firstElementChild) this.sizes.observe(this.el.firstElementChild);
        },
        updated() {
          this.check();
        },
        destroyed() {
          this.sizes.disconnect();
        },
      };
    </script>
    """
  end
end
