defmodule MojaUI.Components.FileUpload do
  @moduledoc """
  A drop area and button for a LiveView upload, with the chosen files listed under it.

  Markup plus a colocated hook (`.FileUpload`), no UI SDK. It draws an
  `allow_upload` of your LiveView: the files, their sizes, progress, refusals
  and a picture preview. The upload itself is LiveView's, so it goes in a form
  with `phx-change`, and you cancel and consume the entries as always:

      <form id="docs-form" phx-change="validate" phx-submit="save">
        <.file_upload id="docs" upload={@uploads.docs} label="Documents" on_cancel="cancel" />
      </form>

      def handle_event("cancel", %{"ref" => ref}, socket),
        do: {:noreply, cancel_upload(socket, :docs, ref)}

  Several files or one, and what is accepted, come from `allow_upload`
  (`max_entries`, `accept`, `max_file_size`). A file that is too large, of the
  wrong kind or one too many is listed with the reason. A file whose upload
  failed has a retry button: it cancels the entry and uploads the same file
  again. If the browser no longer has the file, the file chooser opens.

  `compact` leaves out the drop area: a button and the list, still a drop target.
  A picture gets a small preview unless `preview={false}`; one the browser cannot
  show, such as a HEIC photo in most browsers, gets the icon of its kind.

  With `animate` a chosen file rises into the list, and the icon of the drop area lifts
  while a file is held over it. `icon` is another icon for that area.

  Entries live in the LiveView process. After a reconnect the list is empty; if
  files were listed, a message says the connection was lost and to choose them
  again.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` reaches the file input, whose button shows the
  focus, then each file's buttons. `Enter` or `Space` on the input opens the
  file chooser. After a file is removed, focus moves to the next file's button,
  or back to the input.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Attachment
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Progress, only: [progress: 1]

  @moja_ui_name "file_upload"

  # A refusal: choosing the same file again cannot help, so no retry.
  @refusals [:too_large, :not_accepted, :too_many_files]

  @area "flex w-full flex-col items-center gap-2 rounded-xl border border-dashed " <>
          "border-muted-foreground px-4 py-6 text-center transition-colors " <>
          "motion-reduce:transition-none"

  # LiveView puts this class on the drop target while a file is dragged over it.
  @dragging "[&.phx-drop-target-active]:border-ring [&.phx-drop-target-active]:bg-accent"

  attr :id, :string, required: true, doc: "The element's id; the hook needs it."

  attr :upload, Phoenix.LiveView.UploadConfig,
    required: true,
    doc: "The upload from `allow_upload`, such as `@uploads.docs`."

  attr :on_cancel, :any,
    required: true,
    doc:
      "An event name or `JS`, sent with `phx-value-ref`: call `cancel_upload/3` with it. " <>
        "Retry uses it too."

  attr :target, :any, default: nil, doc: "`phx-target` of `on_cancel`."

  attr :label, :string,
    default: nil,
    doc: ~s(The button's text. Defaults to "Choose a file" or "Choose files".)

  attr :description, :string,
    default: nil,
    doc: "The line that says what is allowed. Defaults to the size limit, and the count."

  attr :compact, :boolean, default: false, doc: "A button and the list, with no drop area."
  attr :preview, :boolean, default: true, doc: "A small preview of a picture."
  attr :icon, :string, default: "upload", doc: "The icon of the drop area."

  attr :animate, :boolean,
    default: false,
    doc: "A chosen file rises into the list, and the area answers a file held over it."

  attr :disabled, :boolean, default: false

  attr :errors, :list,
    default: [],
    doc: "Messages of your own, such as \"Attach the receipt\" after a submit."

  attr :error_text, :any,
    default: nil,
    doc:
      "A function from an upload error to text, for the errors of your own `validator`. " <>
        "`nil` from it keeps the built-in text."

  attr :class, :any, default: nil
  attr :rest, :global

  def file_upload(assigns) do
    upload = assigns.upload
    many? = upload.max_entries > 1

    all_errors =
      Enum.map(upload_errors(upload), &message(&1, upload, assigns.error_text)) ++ assigns.errors

    done = Enum.count(upload.entries, & &1.done?)

    assigns =
      assigns
      |> assign(:all_errors, all_errors)
      |> assign(:done, done)
      |> assign(:hint_id, "#{assigns.id}-hint")
      |> assign(:errors_id, "#{assigns.id}-errors")
      |> assign(:pick_label, assigns.label || default_label(many?))
      |> assign(:hint, assigns.description || default_hint(upload))
      |> assign(:drop_hint, drop_hint(many?))
      |> assign(:area, unless(assigns.compact, do: @area))
      |> assign(:dragging, unless(assigns.disabled, do: @dragging))

    ~H"""
    <div
      id={@id}
      phx-hook=".FileUpload"
      data-slot="file-upload"
      data-name={@upload.name}
      data-auto={@upload.auto_upload? && "true"}
      data-lost={dgettext("moja_ui", "The connection was lost. Choose the files again.")}
      data-compact={@compact && "true"}
      data-disabled={@disabled && "true"}
      class={cn(["flex w-full min-w-0 flex-col gap-3", @class])}
      {@rest}
    >
      <div
        data-slot="file-upload-area"
        phx-drop-target={!@disabled && @upload.ref}
        class={
          cn([
            @area || "flex flex-col items-start gap-1.5 rounded-md border border-transparent",
            @dragging,
            @disabled && "opacity-50",
            @all_errors != [] && !@compact && "border-destructive"
          ])
        }
      >
        <.icon
          :if={!@compact}
          name={@icon}
          class={[
            "size-5 text-muted-foreground",
            @animate &&
              "transition-[translate,color] duration-(--motion-base) ease-enter in-[.phx-drop-target-active]:-translate-y-1 in-[.phx-drop-target-active]:text-foreground"
          ]}
        />
        <span class="inline-flex">
          <.live_file_input
            upload={@upload}
            class="peer sr-only"
            disabled={@disabled}
            aria-describedby={
              [@hint && @hint_id, @all_errors != [] && @errors_id]
              |> Enum.filter(& &1)
              |> Enum.join(" ")
            }
            aria-invalid={@all_errors != [] && "true"}
          />
          <label
            for={@upload.ref}
            data-slot="file-upload-button"
            class={
              cn([
                button_variants(variant: "outline", size: if(@compact, do: "sm", else: "default")),
                "cursor-pointer max-sm:h-10",
                "peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 " <>
                  "peer-focus-visible:outline-ring peer-disabled:pointer-events-none"
              ])
            }
          >
            {@pick_label}
          </label>
        </span>
        <p :if={!@compact} class="text-xs text-muted-foreground max-sm:hidden" aria-hidden="true">
          {@drop_hint}
        </p>
        <p :if={@hint} id={@hint_id} dir="auto" class="text-xs text-muted-foreground">{@hint}</p>
      </div>

      <div :if={@all_errors != []} id={@errors_id} role="alert" class="text-sm text-destructive">
        <p :for={error <- @all_errors}>{error}</p>
      </div>

      <ul :if={@upload.entries != []} class="flex w-full min-w-0 flex-col gap-2">
        <li
          :for={entry <- @upload.entries}
          data-slot="file-upload-item"
          class={@animate && "animate-enter"}
          data-ref={entry.ref}
          data-key={"#{entry.client_name}|#{entry.client_size}"}
        >
          <.file
            id={"#{@id}-#{entry.ref}"}
            upload={@upload}
            entry={entry}
            preview={@preview}
            compact={@compact}
            disabled={@disabled}
            on_cancel={@on_cancel}
            target={@target}
            error_text={@error_text}
          />
        </li>
      </ul>

      <%!-- Filled by the hook: after a reconnect the server knows of no files to say this of. --%>
      <div id={"#{@id}-lost"} phx-update="ignore" class="contents">
        <p
          role="alert"
          data-slot="file-upload-lost"
          class="text-sm text-destructive empty:hidden"
          phx-no-format
        ></p>
      </div>

      <p class="sr-only" role="status">
        {if @done > 0,
          do:
            dngettext("moja_ui", "%{count} file uploaded", "%{count} files uploaded", @done,
              count: @done
            )}
      </p>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".FileUpload">
      // LiveView does the upload. The hook keeps the chosen File objects so a
      // failed one can be sent again, and keeps focus in place when a file's
      // row goes away.
      const key = (file) => `${file.name}|${file.size}`;

      export default {
        mounted() {
          this.files = new Map();
          const keep = (list) => {
            if (list?.length) this.say("");
            for (const file of list || []) this.files.set(key(file), file);
            // LiveView drops a chosen file without a word when nothing handles the change.
            if (list?.length && !this.input().form?.hasAttribute(this.liveSocket.binding("change")))
              console.error(`mojaui file_upload #${this.el.id}: its form needs a phx-change.`);
          };
          // A picture the browser cannot show. LiveView ignores the <img> in patches, so
          // it stays hidden, and the icon after it takes its place. "error" does not bubble.
          this.el.addEventListener(
            "error",
            (e) => {
              if (e.target.matches("img[data-phx-entry-ref]")) e.target.hidden = true;
            },
            true,
          );
          // "input", not "change": LiveView empties a multiple input before "change".
          this.el.addEventListener("input", (e) => {
            if (e.target.type === "file") keep(e.target.files);
          });
          this.el.addEventListener("drop", (e) => keep(e.dataTransfer?.files));
          this.el.addEventListener("click", (e) => {
            const button = e.target.closest("[data-upload-action]");
            if (!button) return;
            const item = button.closest("[data-ref]");
            this.had = false;
            this.removing = {
              ref: item.dataset.ref,
              index: this.items().indexOf(item),
              focused: document.activeElement === button || e.detail === 0,
            };
            if (button.dataset.uploadAction === "retry") {
              const file = this.files.get(item.dataset.key);
              // With no file left, choose it again. This must run inside the click.
              if (file) this.again = file;
              else this.input().click();
            }
          });
        },

        // LiveView drops the entries with the connection, so the person is told.
        disconnected() {
          this.had ||= this.items().length > 0;
        },

        reconnected() {
          this.tellLost();
        },

        tellLost() {
          if (!this.had || this.items().length) return;
          this.had = false;
          this.say(this.el.dataset.lost);
        },

        say(text) {
          const line = this.el.querySelector('[data-slot="file-upload-lost"]');
          if (line.textContent !== text) line.textContent = text;
        },

        updated() {
          this.tellLost();
          const gone = this.removing;
          if (!gone || this.items().some((i) => i.dataset.ref === gone.ref)) return;
          this.removing = null;
          // Under the limit again, LiveView needs a nudge to start what it held back.
          if (this.el.dataset.auto && !this.again) this.uploadTo(this.el, this.el.dataset.name, []);
          if (gone.focused) {
            const rows = this.items();
            const row = rows[Math.min(gone.index, rows.length - 1)];
            (row?.querySelector("[data-upload-action]") || this.input()).focus();
          }
          if (this.again) {
            const file = this.again;
            this.again = null;
            // A new object: LiveView remembers the old one as a cancelled entry.
            const copy = new File([file], file.name, {
              type: file.type,
              lastModified: file.lastModified,
            });
            this.files.set(key(copy), copy);
            this.uploadTo(this.el, this.el.dataset.name, [copy]);
          }
        },

        items() {
          return [...this.el.querySelectorAll("[data-ref]")];
        },

        input() {
          return this.el.querySelector('input[type="file"]');
        },
      };
    </script>
    """
  end

  attr :id, :string, required: true
  attr :upload, :any, required: true
  attr :entry, :any, required: true
  attr :preview, :boolean, required: true
  attr :compact, :boolean, required: true
  attr :disabled, :boolean, required: true
  attr :on_cancel, :any, required: true
  attr :target, :any, required: true
  attr :error_text, :any, required: true

  defp file(assigns) do
    %{upload: upload, entry: entry} = assigns
    errors = upload_errors(upload, entry)

    state =
      cond do
        errors != [] -> "error"
        entry.done? -> "done"
        # Over the limit, LiveView holds back what it has not started yet.
        entry.progress == 0 and :too_many_files in upload_errors(upload) -> "done"
        upload.auto_upload? or entry.progress > 0 -> "uploading"
        true -> "done"
      end

    assigns =
      assigns
      |> assign(:state, state)
      |> assign(:error, List.first(errors))
      |> assign(:retry?, errors != [] and not Enum.any?(errors, &(&1 in @refusals)))
      |> assign(
        :picture?,
        assigns.preview and errors == [] and
          String.starts_with?(entry.client_type || "", "image/")
      )

    ~H"""
    <.attachment id={@id} state={@state} size={if @compact, do: "sm", else: "default"} class="w-full">
      <.attachment_media variant={if @picture?, do: "image", else: "icon"}>
        <.live_img_preview :if={@picture?} entry={@entry} alt="" />
        <.icon
          :if={@picture?}
          name={kind(@entry.client_type)}
          class="hidden [[hidden]+&]:block"
          data-upload-no-preview
        />
        <.icon :if={!@picture? && @state == "error"} name="circle-alert" />
        <.icon :if={!@picture? && @state != "error"} name={kind(@entry.client_type)} />
      </.attachment_media>
      <.attachment_content>
        <.attachment_title>{@entry.client_name}</.attachment_title>
        <.attachment_description class="whitespace-normal" role={@error && "alert"}>
          <%= cond do %>
            <% @error -> %>
              {message(@error, @upload, @error_text)}
            <% @state == "uploading" -> %>
              <bdi>{@entry.progress}%</bdi> · <bdi>{size(@entry.client_size)}</bdi>
            <% true -> %>
              <bdi>{size(@entry.client_size)}</bdi>
          <% end %>
        </.attachment_description>
        <.progress
          :if={@state == "uploading"}
          value={@entry.progress}
          label={dgettext("moja_ui", "Uploading %{name}", name: @entry.client_name)}
          class="mt-1.5 h-1"
        />
      </.attachment_content>
      <.attachment_actions>
        <.attachment_action
          :if={@retry?}
          label={dgettext("moja_ui", "Try %{name} again", name: @entry.client_name)}
          class="max-sm:size-10"
          disabled={@disabled}
          data-upload-action="retry"
          phx-click={@on_cancel}
          phx-value-ref={@entry.ref}
          phx-target={@target}
        >
          <.icon name="rotate-ccw" />
        </.attachment_action>
        <.attachment_action
          label={
            if @state == "uploading",
              do: dgettext("moja_ui", "Cancel %{name}", name: @entry.client_name),
              else: dgettext("moja_ui", "Remove %{name}", name: @entry.client_name)
          }
          class="max-sm:size-10"
          disabled={@disabled}
          data-upload-action="cancel"
          phx-click={@on_cancel}
          phx-value-ref={@entry.ref}
          phx-target={@target}
        >
          <.icon name="x" />
        </.attachment_action>
      </.attachment_actions>
    </.attachment>
    """
  end

  # The picture of a file with no preview.
  defp kind("image/" <> _), do: "image"
  defp kind("audio/" <> _), do: "file-audio"
  defp kind(_), do: "file-text"

  defp default_label(true), do: dgettext("moja_ui", "Choose files")
  defp default_label(false), do: dgettext("moja_ui", "Choose a file")

  defp drop_hint(true), do: dgettext("moja_ui", "or drop them here")
  defp drop_hint(false), do: dgettext("moja_ui", "or drop it here")

  defp default_hint(%{max_entries: 1} = upload),
    do: dgettext("moja_ui", "Up to %{size}", size: size(upload.max_file_size))

  defp default_hint(upload) do
    dgettext("moja_ui", "At most %{count} files, up to %{size} each",
      count: upload.max_entries,
      size: size(upload.max_file_size)
    )
  end

  defp message(error, upload, fun) do
    (fun && fun.(error)) || built_in(error, upload)
  end

  defp built_in(:too_large, upload),
    do: dgettext("moja_ui", "Larger than %{size}", size: size(upload.max_file_size))

  defp built_in(:not_accepted, _upload),
    do: dgettext("moja_ui", "This kind of file is not allowed")

  defp built_in(:too_many_files, upload) do
    dngettext(
      "moja_ui",
      "Too many files. Choose only %{count}.",
      "Too many files. Choose at most %{count}.",
      upload.max_entries,
      count: upload.max_entries
    )
  end

  defp built_in(_error, _upload), do: dgettext("moja_ui", "The upload failed")

  # Decimal units, as file managers on phones and Macs show them.
  defp size(bytes) when bytes < 1_000, do: dgettext("moja_ui", "%{size} B", size: bytes)

  defp size(bytes) when bytes < 1_000_000,
    do: dgettext("moja_ui", "%{size} KB", size: number(bytes / 1_000))

  defp size(bytes) when bytes < 1_000_000_000,
    do: dgettext("moja_ui", "%{size} MB", size: number(bytes / 1_000_000))

  defp size(bytes), do: dgettext("moja_ui", "%{size} GB", size: number(bytes / 1_000_000_000))

  # One decimal, and none when it would be `.0`.
  defp number(value) do
    rounded = Float.round(value, 1)
    if rounded == trunc(rounded), do: trunc(rounded), else: rounded
  end
end
