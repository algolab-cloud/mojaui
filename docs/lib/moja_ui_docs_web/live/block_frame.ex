defmodule MojaUIDocsWeb.BlockFrame do
  @moduledoc """
  One block of the gallery: its preview in a frame of its own (the example
  route, `?frame=1`), at the width of a computer, a tablet or a phone, and its
  code, file by file. Where the block has more examples (loading, empty), a list
  chooses which one shows.

  The preview is an `<iframe>`, so the block answers to the width it is given.
  It stays in the page while the code is shown. Refreshing changes its id, so the
  browser loads it again. A file is read only when it is shown.
  """
  use Phoenix.LiveComponent
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.NativeSelect, only: [native_select: 1]
  import MojaUI.Components.Segmented
  import MojaUI.Components.Separator
  import MojaUIDocsWeb.PageComponents
  import MojaUIDocsWeb.PageIcons

  alias MojaUIDocs.{Examples, Registry}

  @components Path.expand("../../../../priv/registry/components", __DIR__)

  @impl true
  def mount(socket),
    do:
      {:ok,
       assign(socket,
         view: "preview",
         width: "computer",
         file: "example",
         example: "basic",
         turn: 0
       )}

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:files, fn -> files(assigns.entry) end)
     |> assign(:examples, examples(assigns.entry))}
  end

  @impl true
  def handle_event("view", %{"value" => view}, socket) when view in ~w(preview code),
    do: {:noreply, assign(socket, view: view)}

  def handle_event("width", %{"width" => width}, socket) when width in ~w(computer tablet phone),
    do: {:noreply, assign(socket, width: width)}

  def handle_event("example", %{"example" => example}, socket) do
    if List.keymember?(socket.assigns.examples, example, 1),
      do: {:noreply, assign(socket, example: example)},
      else: {:noreply, socket}
  end

  def handle_event("refresh", _params, socket),
    do: {:noreply, update(socket, :turn, &(&1 + 1))}

  def handle_event("file", %{"file" => file}, socket) do
    if List.keymember?(socket.assigns.files, file, 0),
      do: {:noreply, assign(socket, file: file)},
      else: {:noreply, socket}
  end

  defp examples(entry),
    do: for(e <- Examples.for_component(entry["name"]), do: {e.module.title(), e.name})

  # The example that uses the block, the block itself, then what it is built of.
  defp files(entry) do
    name = entry["name"]

    [{"example", "#{name}_example.ex"}, {name, "#{name}.ex"}] ++
      for dep <- Enum.sort(entry["depends_on"] || []),
          File.exists?(Path.join(@components, dep <> ".ex")),
          do: {dep, dep <> ".ex"}
  end

  # `file` is one of `files/1` and `example` one of `examples/1`, never a name
  # from the browser.
  defp read(%{"name" => name}, "example", example),
    do: Examples.host_source(name, Examples.source(name, example))

  defp read(_entry, file, _example),
    do: @components |> Path.join(file <> ".ex") |> File.read!() |> Examples.host_module()

  @impl true
  def render(assigns) do
    name = assigns.entry["name"]

    assigns =
      assign(assigns,
        name: name,
        title: Registry.description(assigns.entry),
        src:
          "/examples/#{name}/#{assigns.example}?frame=#{fit(name)}&locale=#{assigns.locale}#{start(name, assigns.example)}",
        command: "mix moja_ui.add #{name}",
        code: if(assigns.view == "code", do: read(assigns.entry, assigns.file, assigns.example))
      )

    ~H"""
    <section id={@id} aria-labelledby={"#{@id}-title"} class="flex min-w-0 flex-col gap-3">
      <div class="flex flex-wrap items-center gap-x-4 gap-y-3">
        <.segmented_tabs
          class="max-md:order-2"
          items={[
            %{value: "preview", label: dgettext("pages", "Preview")},
            %{value: "code", label: dgettext("pages", "Code")}
          ]}
          value={@view}
          label={dgettext("pages", "Preview or code")}
          on_change="view"
          target={@myself}
        />
        <.separator orientation="vertical" class="h-4! max-md:hidden" />
        <h2 id={"#{@id}-title"} class="min-w-0 flex-1 text-sm font-medium max-md:basis-full">
          <.link navigate={"/components/" <> @name} class="hover:underline hover:underline-offset-4">
            {@title}
          </.link>
        </h2>
        <form
          :if={length(@examples) > 1}
          id={"#{@id}-examples"}
          phx-change="example"
          phx-target={@myself}
          class="max-md:order-3"
        >
          <.native_select
            id={"#{@id}-example"}
            name="example"
            size="sm"
            value={@example}
            options={@examples}
            aria-label={dgettext("pages", "Example")}
            class="max-w-56"
          />
        </form>
        <div
          :if={@view == "preview"}
          role="group"
          aria-label={dgettext("pages", "Preview")}
          class="flex h-9 items-center gap-0.5 rounded-md border p-0.5 max-md:order-3"
        >
          <.button
            :for={
              {width, icon, text} <- [
                {"computer", "monitor", dgettext("pages", "Computer width")},
                {"tablet", "tablet", dgettext("pages", "Tablet width")},
                {"phone", "smartphone", dgettext("pages", "Phone width")}
              ]
            }
            variant="ghost"
            size="icon"
            label={text}
            title={text}
            aria-pressed={to_string(@width == width)}
            phx-click="width"
            phx-value-width={width}
            phx-target={@myself}
            class="size-7.5 rounded-sm aria-pressed:bg-accent max-lg:hidden"
          >
            <.page_icon name={icon} />
          </.button>
          <.separator orientation="vertical" class="mx-0.5 h-4! max-lg:hidden" />
          <.button
            variant="ghost"
            size="icon"
            href={@src}
            target="_blank"
            label={dgettext("pages", "Open in a new tab")}
            title={dgettext("pages", "Open in a new tab")}
            class="size-7.5 rounded-sm"
          >
            <.page_icon name="maximize" />
          </.button>
          <.button
            variant="ghost"
            size="icon"
            label={dgettext("pages", "Load again")}
            title={dgettext("pages", "Load again")}
            phx-click="refresh"
            phx-target={@myself}
            class="size-7.5 rounded-sm"
          >
            <.page_icon name="refresh-cw" class="size-3.5" />
          </.button>
        </div>
        <.copy_button
          id={"#{@id}-copy"}
          text={@command}
          label={dgettext("pages", "Copy: %{text}", text: @command)}
          variant="outline"
          size="default"
          class="max-w-full font-mono text-xs max-lg:hidden"
        >
          <span class="truncate">{@command}</span>
        </.copy_button>
      </div>

      <div class={["rounded-xl bg-muted/60", @view != "preview" && "hidden"]}>
        <div class={[
          "mx-auto overflow-hidden rounded-xl border bg-background",
          @width == "tablet" && "max-w-3xl",
          @width == "phone" && "max-w-97.5"
        ]}>
          <iframe
            id={"#{@id}-frame-#{@turn}"}
            src={@src}
            title={@title}
            loading="lazy"
            phx-hook=".KeepFocus"
            class={["block w-full bg-background", height(@name)]}
          ></iframe>
        </div>
      </div>

      <script :type={Phoenix.LiveView.ColocatedHook} name=".KeepFocus">
        // A block that focuses its own field as it loads must not take the
        // reader out of the page: only a pointer or Tab goes into a preview.
        export default {
          mounted() {
            let tab = 0;
            this.onKey = (e) => { if (e.key === "Tab") tab = Date.now(); };
            this.onBlur = () => {
              if (this.el.matches(":hover") || Date.now() - tab < 500) return;
              setTimeout(() => {
                if (document.activeElement !== this.el) return;
                this.el.blur();
                window.focus();
              });
            };
            addEventListener("keydown", this.onKey);
            addEventListener("blur", this.onBlur);
          },
          destroyed() {
            removeEventListener("keydown", this.onKey);
            removeEventListener("blur", this.onBlur);
          },
        };
      </script>

      <div
        :if={@code}
        class={["flex min-w-0 overflow-hidden rounded-xl border max-md:flex-col", height(@name)]}
      >
        <nav
          aria-label={dgettext("pages", "Files")}
          class="flex w-64 shrink-0 flex-col gap-4 overflow-y-auto border-e bg-muted/40 p-2 pt-4 max-md:hidden"
        >
          <div :for={{heading, files} <- grouped(@files)} class="grid gap-0.5">
            <p class="mb-1 px-2 text-xs text-muted-foreground">{heading}</p>
            <button
              :for={{file, text} <- files}
              type="button"
              aria-current={@file == file && "true"}
              phx-click="file"
              phx-value-file={file}
              phx-target={@myself}
              class="flex h-8 items-center gap-2 rounded-md px-2 text-start font-mono text-xs hover:bg-accent aria-current:bg-accent aria-current:font-medium"
            >
              <.page_icon name="file-code" class="text-muted-foreground" />
              <span class="truncate">{text}</span>
            </button>
          </div>
        </nav>
        <form
          id={"#{@id}-files"}
          phx-change="file"
          phx-target={@myself}
          class="border-b p-2 md:hidden"
        >
          <.native_select
            id={"#{@id}-file"}
            name="file"
            value={@file}
            options={Enum.map(@files, fn {file, text} -> {text, file} end)}
            aria-label={dgettext("pages", "File")}
          />
        </form>
        <div class="min-h-0 min-w-0 flex-1 overflow-y-auto">
          <.file_code
            id={"#{@id}-code-#{@file}"}
            title={path(@files, @file)}
            code={@code}
            class="rounded-none border-0"
          />
        </div>
      </div>
      <p :if={@code} class="flex items-start gap-2 text-sm text-muted-foreground">
        <.icon name="info" class="mt-0.5" />
        {dgettext(
          "pages",
          "MyAppWeb stands for your app. The command puts its real name in."
        )}
      </p>
    </section>
    """
  end

  defp grouped([example, block | rest]) do
    [
      {dgettext("pages", "How to use it"), [example]},
      {dgettext("pages", "The block"), [block]},
      {dgettext("pages", "What it is built of"), rest}
    ]
    |> Enum.reject(fn {_heading, files} -> files == [] end)
  end

  # Where the file is in an app. The example is the reader's own page.
  defp path(files, "example"), do: files |> List.keyfind("example", 0) |> elem(1)
  defp path(_files, file), do: "lib/my_app_web/components/ui/#{file}.ex"

  # A form alone stands in the middle of its frame; the others fill it.
  defp fit(name) when name in ~w(sign_in_simple sign_up_simple sign_in_email sign_up_email),
    do: "center"

  defp fit(_name), do: "1"

  # Some blocks are nothing to look at until something is open.
  defp start("app_inbox", "basic"), do: "&message=1"
  defp start("sidebar_dialog", _example), do: "&open=1"
  defp start(_name, _example), do: ""

  defp height("sign_" <> _), do: "h-180"
  defp height(_name), do: "h-200"
end
