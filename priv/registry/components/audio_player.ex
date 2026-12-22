defmodule MojaUI.Components.AudioPlayer do
  @moduledoc """
  A player for one sound: play and pause, position, time, speed and download.

  Class B: markup plus a colocated hook (`.AudioPlayer`), no UI SDK. It draws
  its own controls over a plain `<audio>` element.

      <.audio_player id="greeting" src={@url} label="Greeting" />

  `compact` is a row for a list: play, name, position and time, with no speed or
  download. When one player starts, every other one on the page stops.

  Give `duration` in seconds when the server knows it, so the length shows
  before the sound is read. `loading` is for the time the server is still
  getting the address, and `error` for a sound it could not get, with
  `on_retry` to ask again. A sound the browser cannot read shows its own error
  with a retry that reads it again.

  A server patch does not stop or rewind a playing sound. A new `src` starts
  again from the beginning.

  ## Keyboard

  Pattern: Slider

  | Key | Action |
  |---|---|
  | `Enter`, `Space` | On the play button, plays or pauses |
  | `ArrowRight`, `ArrowUp` | On the position, moves five seconds on |
  | `ArrowLeft`, `ArrowDown` | On the position, moves five seconds back |
  | `PageUp`, `PageDown` | On the position, moves thirty seconds on or back |
  | `Home` | On the position, goes to the start |
  | `End` | On the position, goes to the end |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1, button_variants: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.NativeSelect, only: [native_select: 1]
  import MojaUI.Components.Slider, only: [slider: 1]

  @moja_ui_name "audio_player"

  @speeds ~w(0.75 1 1.25 1.5 2)

  attr :id, :string, required: true, doc: "The element's id; the hook needs it."
  attr :src, :string, default: nil, doc: "The sound's address. With none, the player waits."

  attr :label, :string,
    required: true,
    doc: "The sound's name, shown and used to name every control."

  attr :duration, :any, default: nil, doc: "The length in seconds, when the server knows it."
  attr :compact, :boolean, default: false, doc: "A row for a list, with no speed or download."

  attr :download, :any,
    default: true,
    doc: "`false` for no download button, or the file name to save as."

  attr :preload, :string,
    default: "metadata",
    values: ~w(none metadata auto),
    doc: "As on `<audio>`. In a long list, `none` with `duration` reads nothing early."

  attr :loading, :boolean, default: false

  attr :error, :string,
    default: nil,
    doc: "A message from the server, shown in place of the controls."

  attr :on_retry, :any, default: nil, doc: "Sent by the retry button beside `error`."
  attr :target, :any, default: nil, doc: "`phx-target` of `on_retry`."
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global

  def audio_player(assigns) do
    length = seconds(assigns.duration)
    off = assigns.disabled or assigns.loading or assigns.src in [nil, ""]

    assigns =
      assigns
      |> assign(:length, length)
      |> assign(:off, off)
      |> assign(:speeds, Enum.map(@speeds, &{"#{&1}×", &1}))
      |> assign(:time, clock(0) <> " / " <> if(length, do: clock(length), else: "–:––"))

    ~H"""
    <div
      id={@id}
      phx-hook=".AudioPlayer"
      role="group"
      aria-label={@label}
      aria-busy={@loading && "true"}
      data-slot="audio-player"
      data-state={if @loading, do: "loading", else: "paused"}
      data-server-loading={@loading && "true"}
      data-server-error={@error && "true"}
      data-off={(@off || @error != nil) && "true"}
      data-compact={@compact && "true"}
      data-duration={@length}
      data-play={dgettext("moja_ui", "Play %{name}", name: @label)}
      data-pause={dgettext("moja_ui", "Pause %{name}", name: @label)}
      data-of={dgettext("moja_ui", "%{time} of %{total}", time: "{time}", total: "{total}")}
      class={
        cn([
          "group/audio flex w-full min-w-0 flex-wrap items-center gap-x-3 gap-y-1",
          @disabled && "opacity-50",
          @class
        ])
      }
      {@rest}
    >
      <audio :if={@src not in [nil, ""]} id={"#{@id}-audio"} src={@src} preload={@preload}></audio>

      <.button
        variant={if @compact, do: "ghost", else: "outline"}
        size="icon"
        class="shrink-0 max-sm:size-10"
        label={dgettext("moja_ui", "Play %{name}", name: @label)}
        disabled={@off || @error != nil}
        data-audio-toggle
      >
        <svg
          xmlns="http://www.w3.org/2000/svg"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          stroke-width="2"
          stroke-linecap="round"
          stroke-linejoin="round"
          class="size-4 group-data-[state=loading]/audio:hidden group-data-[state=playing]/audio:hidden"
          data-icon="play"
          aria-hidden="true"
        >
          <path d="M5 5a2 2 0 0 1 3.008-1.728l11.997 6.998a2 2 0 0 1 .003 3.458l-12 7A2 2 0 0 1 5 19z" />
        </svg>
        <svg
          xmlns="http://www.w3.org/2000/svg"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          stroke-width="2"
          stroke-linecap="round"
          stroke-linejoin="round"
          class="hidden size-4 group-data-[state=playing]/audio:block"
          data-icon="pause"
          aria-hidden="true"
        >
          <rect x="14" y="3" width="5" height="18" rx="1" />
          <rect x="5" y="3" width="5" height="18" rx="1" />
        </svg>
        <.icon
          name="loader-circle"
          class="hidden animate-spin motion-reduce:animate-none group-data-[state=loading]/audio:block"
        />
      </.button>

      <div class={
        cn([
          "flex min-w-0 flex-1 basis-40 flex-col",
          @compact && "sm:flex-row sm:items-center sm:gap-3"
        ])
      }>
        <span class={cn(["truncate text-sm font-medium", @compact && "sm:w-40 sm:shrink-0"])}>
          {@label}
        </span>
        <p
          :if={@loading}
          class="text-xs text-muted-foreground"
          role="status"
          data-slot="audio-loading"
        >
          {dgettext("moja_ui", "Loading")}
        </p>
        <div
          :if={@error}
          class="flex min-w-0 items-center gap-2 text-xs text-destructive"
          data-slot="audio-server-error"
        >
          <span role="alert">{@error}</span>
          <.button
            :if={@on_retry}
            variant="outline"
            size="sm"
            class="max-sm:h-10"
            phx-click={@on_retry}
            phx-target={@target}
            disabled={@disabled}
          >
            {dgettext("moja_ui", "Try again")}
          </.button>
        </div>
        <div
          class="hidden min-w-0 items-center gap-2 text-xs text-destructive"
          data-slot="audio-error"
        >
          <span role="alert" data-message={dgettext("moja_ui", "This sound could not be played")}></span>
          <.button variant="outline" size="sm" class="max-sm:h-10" data-audio-retry>
            {dgettext("moja_ui", "Try again")}
          </.button>
        </div>
        <div
          class={cn(["flex min-w-0 flex-1 items-center gap-2", (@loading || @error) && "hidden"])}
          data-slot="audio-track"
        >
          <.slider
            id={"#{@id}-position"}
            min={0}
            max={@length || 100}
            step={0.01}
            value={0}
            disabled={@off || @length == nil}
            class="min-w-0 flex-1 max-sm:h-10"
            aria-label={dgettext("moja_ui", "Position in %{name}", name: @label)}
            aria-valuetext={clock(0)}
            data-audio-position
          />
          <span
            class="shrink-0 text-xs text-muted-foreground tabular-nums"
            dir="ltr"
            data-audio-time
          >
            {@time}
          </span>
        </div>
      </div>

      <div
        :if={!@compact && !@loading && !@error}
        class="ms-auto flex shrink-0 items-center gap-1 group-data-[state=error]/audio:hidden"
      >
        <.native_select
          id={"#{@id}-speed"}
          size="sm"
          options={@speeds}
          value="1"
          disabled={@off}
          class="max-sm:data-[size=sm]:h-10"
          aria-label={dgettext("moja_ui", "Speed of %{name}", name: @label)}
          data-audio-speed
        />
        <%!-- A plain link: `<.link>` refuses the `data:` and `blob:` addresses a sound can have. --%>
        <a
          :if={@download != false && @src not in [nil, ""]}
          href={!@disabled && @src}
          download={if is_binary(@download), do: @download, else: ""}
          aria-label={dgettext("moja_ui", "Download %{name}", name: @label)}
          aria-disabled={@disabled && "true"}
          role={@disabled && "link"}
          data-slot="audio-download"
          class={cn([button_variants(variant: "ghost", size: "icon"), "max-sm:size-10"])}
        >
          <svg
            xmlns="http://www.w3.org/2000/svg"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
            class="size-4"
            aria-hidden="true"
          >
            <path d="M12 15V3" /><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
            <path d="m7 10 5 5 5-5" />
          </svg>
        </a>
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".AudioPlayer">
      // The <audio> element holds the state; the controls are painted from it,
      // and painted again after every server patch.
      const clock = (value) => {
        const total = Math.max(0, Math.floor(value));
        const hours = Math.floor(total / 3600);
        const minutes = Math.floor(total / 60) % 60;
        const two = (n) => String(n).padStart(2, "0");
        return hours ? `${hours}:${two(minutes)}:${two(total % 60)}` : `${minutes}:${two(total % 60)}`;
      };

      export default {
        mounted() {
          this.speed = "1";
          this.waiting = false;
          this.failed = false;
          this.on = (e) => this.media(e);
          this.el.addEventListener("click", (e) => this.click(e));
          this.el.addEventListener("keydown", (e) => this.key(e));
          // The controls are no part of a form the player happens to sit in.
          for (const type of ["input", "change"]) {
            this.el.addEventListener(type, (e) => {
              e.stopPropagation();
              if (!this.audio) return;
              if (e.target.matches("[data-audio-position]")) this.seek(Number(e.target.value));
              if (e.target.matches("[data-audio-speed]")) {
                this.speed = e.target.value;
                this.audio.playbackRate = Number(this.speed);
              }
            });
          }
          this.bind();
          this.paint();
        },

        updated() {
          this.bind();
          this.paint();
        },

        destroyed() {
          this.audio?.pause();
        },

        // Listens to the audio element, which appears once there is a src.
        bind() {
          const audio = this.el.querySelector("audio");
          const src = audio?.getAttribute("src") || null;
          if (audio === this.audio && src === this.src) return;
          if (this.audio && this.audio !== audio) this.audio.pause();
          this.audio = audio;
          this.src = src;
          this.waiting = false;
          this.failed = !!audio?.error;
          this.at = 0;
          if (!audio) return;
          for (const type of ["play", "playing", "pause", "ended", "waiting", "canplay", "timeupdate", "loadedmetadata", "durationchange", "seeked", "error"]) {
            audio.addEventListener(type, this.on);
          }
        },

        media(event) {
          const type = event.type;
          if (event.target !== this.audio) return;
          if (type === "play") {
            for (const other of document.querySelectorAll('[data-slot="audio-player"] audio')) {
              if (other !== this.audio) other.pause();
            }
            this.audio.playbackRate = Number(this.speed);
          }
          if (type === "waiting") this.waiting = !this.audio.paused;
          if (["playing", "canplay", "pause", "seeked"].includes(type)) this.waiting = false;
          if (type === "error") this.failed = true;
          if (type === "loadedmetadata") {
            this.failed = false;
            if (this.at) this.audio.currentTime = this.at;
          }
          this.paint();
        },

        click(event) {
          if (event.target.closest("[data-audio-retry]")) {
            this.failed = false;
            this.audio?.load();
            this.paint();
            this.el.querySelector("[data-audio-toggle]").focus();
            return;
          }
          if (!event.target.closest("[data-audio-toggle]") || !this.audio) return;
          if (this.audio.paused) {
            this.waiting = this.audio.readyState < 3;
            this.audio.play().catch(() => {
              this.waiting = false;
              this.paint();
            });
          } else {
            this.audio.pause();
          }
          this.paint();
        },

        key(event) {
          if (!event.target.matches("[data-audio-position]")) return;
          if (event.metaKey || event.ctrlKey || event.altKey) return;
          const total = this.total();
          const at = Number(event.target.value);
          const forward = getComputedStyle(event.target).direction === "rtl" ? "ArrowLeft" : "ArrowRight";
          const back = forward === "ArrowRight" ? "ArrowLeft" : "ArrowRight";
          const to = {
            [forward]: at + 5,
            [back]: at - 5,
            ArrowUp: at + 5,
            ArrowDown: at - 5,
            PageUp: at + 30,
            PageDown: at - 30,
            Home: 0,
            End: total,
          }[event.key];
          if (to === undefined || !total) return;
          event.preventDefault();
          this.seek(Math.min(total, Math.max(0, to)));
        },

        seek(to) {
          if (!this.audio) return;
          // Before the sound is read, the place is kept until its length is known.
          if (this.audio.readyState === 0) {
            this.at = to;
            if (this.audio.preload === "none") this.audio.load();
          }
          this.audio.currentTime = to;
          this.at = to;
          this.paint();
        },

        total() {
          const read = this.audio?.duration;
          if (Number.isFinite(read) && read > 0) return read;
          return Number(this.el.dataset.duration) || 0;
        },

        paint() {
          const audio = this.audio;
          const busy = this.el.dataset.serverLoading === "true" || this.waiting;
          const playing = !!audio && !audio.paused && !audio.ended;
          this.el.dataset.state = this.failed ? "error" : busy ? "loading" : playing ? "playing" : "paused";

          const toggle = this.el.querySelector("[data-audio-toggle]");
          toggle.setAttribute("aria-label", playing ? this.el.dataset.pause : this.el.dataset.play);
          const off = this.el.dataset.off === "true" || this.failed;
          toggle.disabled = off;

          const error = this.el.querySelector('[data-slot="audio-error"]');
          const message = error.querySelector("[data-message]");
          error.classList.toggle("hidden", !this.failed);
          error.classList.toggle("flex", this.failed);
          const text = this.failed ? message.dataset.message : "";
          if (message.textContent !== text) message.textContent = text;

          const track = this.el.querySelector('[data-slot="audio-track"]');
          const { serverLoading, serverError } = this.el.dataset;
          track.classList.toggle("hidden", this.failed || !!serverLoading || !!serverError);

          const speed = this.el.querySelector("[data-audio-speed]");
          if (speed) speed.value = this.speed;

          const total = this.total();
          const now = audio && audio.readyState > 0 ? audio.currentTime : this.at || 0;
          const slider = this.el.querySelector("[data-audio-position]");
          if (total) {
            slider.max = String(total);
            slider.disabled = off;
          }
          slider.value = String(now);
          slider.style.setProperty("--moja-slider-fraction", total ? (now / total).toFixed(4) : "0");
          const totalText = total ? clock(total) : "–:––";
          slider.setAttribute("aria-valuetext", this.el.dataset.of.replace("{time}", clock(now)).replace("{total}", total ? totalText : "?"));
          this.el.querySelector("[data-audio-time]").textContent = `${clock(now)} / ${totalText}`;
        },
      };
    </script>
    """
  end

  defp seconds(value) when is_number(value) and value > 0, do: value
  defp seconds(_), do: nil

  defp clock(value) do
    total = trunc(value)
    {hours, minutes, seconds} = {div(total, 3600), rem(div(total, 60), 60), rem(total, 60)}
    two = &String.pad_leading(Integer.to_string(&1), 2, "0")

    if hours > 0,
      do: "#{hours}:#{two.(minutes)}:#{two.(seconds)}",
      else: "#{minutes}:#{two.(seconds)}"
  end
end
