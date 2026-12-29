defmodule MojaUIDocsWeb.HomeTiles do
  @moduledoc """
  "Play with it" on the home page: tiles with real components, all of them running. Some are
  examples from the registry, as on the component's own page; the payment, the booking, the
  chat and the stars keep their state here. Nothing is saved.

  The filter hides tiles and does not take them away, so what somebody did in one stays.
  """
  use Phoenix.LiveComponent
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.CN, only: [cn: 1]
  import MojaUI.Components.Avatar
  import MojaUI.Components.Badge, only: [badge: 1]
  import MojaUI.Components.Bubble
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Calendar, only: [calendar: 1]
  import MojaUI.Components.Card
  import MojaUI.Components.ColorPicker, only: [color_picker: 1]
  import MojaUI.Components.Empty
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.InputGroup
  import MojaUI.Components.Label, only: [label: 1]
  import MojaUI.Components.Message
  import MojaUI.Components.MessageScroller
  import MojaUI.Components.RadioGroup
  import MojaUI.Components.Rating
  import MojaUI.Components.Segmented, only: [live_dot: 1, segmented_tabs: 1]
  import MojaUI.Components.ToggleGroup
  import MojaUIDocsWeb.PageIcons

  alias MojaUI.Examples
  alias MojaUIDocs.{Nav, Registry}

  # The component, what one does with it, how many rows of the grid it takes, and the example
  # that is shown; a piece without one is written below. The order fills the three columns.
  @tiles [
    {"color_picker", ~w(drag), 5, :colour},
    {"card", ~w(press type), 7, :payment},
    {"sortable", ~w(drag), 5, Examples.Sortable.Basic},
    {"animated_number", ~w(press), 3, Examples.AnimatedNumber.Basic},
    {"signature_pad", ~w(drag), 5, Examples.SignaturePad.Basic},
    {"message", ~w(type), 7, :chat},
    {"audio_player", ~w(press), 3, Examples.AudioPlayer.Basic},
    {"calendar", ~w(choose), 8, :booking},
    {"hold_button", ~w(press), 3, Examples.HoldButton.Basic},
    {"input_otp", ~w(type), 3, Examples.InputOtp.Basic},
    {"time_chart", ~w(hover), 5, Examples.TimeChart.Hover},
    {"cascader", ~w(choose), 2, Examples.Cascader.Columns},
    {"rating", ~w(press), 4, :stars},
    {"slider", ~w(drag), 3, Examples.Slider.TwoHandles},
    {"swap", ~w(press), 3, Examples.Swap.Basic}
  ]

  # A phone shows these first; the rest are one press away, under their filter.
  @phone ~w(color_picker card sortable animated_number message hold_button time_chart)

  @kinds ~w(all new press drag type choose)

  @doc "The components that have a tile."
  def names, do: Enum.map(@tiles, &elem(&1, 0))

  @impl true
  def mount(socket) do
    {:ok,
     assign(socket,
       kind: "all",
       # Tiles come in softly after a choice, and not when the page opens.
       chosen: false,
       method: "mobile",
       phone: "",
       pay_error: nil,
       paid: false,
       day: day(2),
       slot: "10:30",
       messages: first_messages(),
       stars: nil
     )}
  end

  @impl true
  def handle_event("kind", %{"value" => kind}, socket) when kind in @kinds,
    do: {:noreply, assign(socket, kind: kind, chosen: true)}

  def handle_event("pay_change", params, socket) do
    {:noreply,
     assign(socket,
       method: params["method"] || socket.assigns.method,
       phone: params["phone"] || socket.assigns.phone,
       pay_error: nil
     )}
  end

  def handle_event("pay", params, socket) do
    phone = params["phone"] || ""

    if socket.assigns.method == "mobile" and
         String.length(String.replace(phone, ~r/\D/, "")) < 9 do
      {:noreply, assign(socket, phone: phone, pay_error: :phone)}
    else
      {:noreply, assign(socket, phone: phone, pay_error: nil, paid: true)}
    end
  end

  def handle_event("pay_again", _params, socket),
    do: {:noreply, assign(socket, paid: false, phone: "", pay_error: nil)}

  def handle_event("day", %{"value" => day}, socket),
    do: {:noreply, assign(socket, day: day, slot: nil)}

  def handle_event("slot", %{"value" => slot}, socket), do: {:noreply, assign(socket, slot: slot)}

  def handle_event("send", %{"text" => text}, socket) do
    case String.trim(text) do
      "" ->
        {:noreply, socket}

      text ->
        text = String.slice(text, 0, 200)
        # The last twenty, so that a page left open does not grow.
        id = System.unique_integer([:positive, :monotonic])

        messages =
          socket.assigns.messages ++
            [%{id: "m#{id}", mine: true, text: text}, %{id: "a#{id}", mine: false, text: :reply}]

        {:noreply, assign(socket, messages: Enum.take(messages, -20))}
    end
  end

  def handle_event("rate", %{"stars" => stars}, socket),
    do: {:noreply, assign(socket, stars: stars)}

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, tiles: tiles(assigns.kind), kinds: kinds())

    ~H"""
    <div id={@id}>
      <.segmented_tabs
        label={dgettext("pages", "What to do with the tiles")}
        value={@kind}
        items={@kinds}
        on_change="kind"
        target={@myself}
      />
      <ul class="mt-6 grid gap-4 md:grid-flow-dense md:auto-rows-[4rem] md:grid-cols-2 lg:grid-cols-3">
        <li
          :for={tile <- @tiles}
          id={"#{@id}-tile-#{tile.name}"}
          data-tile={tile.name}
          class={
            cn([
              "group/tile relative min-w-0 flex-col rounded-2xl border border-border/70 bg-card transition-[border-color,box-shadow] duration-(--motion-base) focus-within:border-ring/50 hover:border-ring/50 hover:shadow-sm",
              row(tile.rows),
              @chosen &&
                "transition-[border-color,box-shadow,opacity,scale] motion-safe:starting:scale-97 motion-safe:starting:opacity-0",
              cond do
                !tile.shown -> "hidden"
                @kind == "all" and !tile.phone -> "hidden md:flex"
                true -> "flex"
              end
            ])
          }
        >
          <.badge :if={tile.new} variant="secondary" class="absolute start-3 top-3">
            {dgettext("pages", "New")}
          </.badge>
          <div class={[
            "grid min-h-0 flex-1 place-items-center px-5 pb-2 *:max-w-full *:p-0",
            if(tile.new, do: "pt-10", else: "pt-5")
          ]}>
            <.live_component
              :if={is_atom(tile.show) and tile.example?}
              module={tile.show}
              id={"#{@id}-#{tile.name}"}
            />
            <%!-- Without the eyedropper: only some browsers have it, and it would push the sliders. --%>
            <.color_picker
              :if={tile.show == :colour}
              id={"#{@id}-colour"}
              value="rgb(47 127 184 / 90%)"
              variant="inline"
              format="hex"
              alpha
              parts={~w(area sliders text)}
              contrast="rgb(255 255 255)"
              label={dgettext("pages", "Main colour")}
            />
            <.payment
              :if={tile.show == :payment}
              id={@id}
              method={@method}
              phone={@phone}
              error={@pay_error}
              paid={@paid}
              myself={@myself}
            />
            <.booking
              :if={tile.show == :booking}
              id={@id}
              day={@day}
              slot={@slot}
              myself={@myself}
            />
            <.chat :if={tile.show == :chat} id={@id} messages={@messages} myself={@myself} />
            <.feedback :if={tile.show == :stars} id={@id} stars={@stars} myself={@myself} />
          </div>
          <.link
            navigate={tile.path}
            class="group/name flex items-center justify-between gap-2 rounded-b-2xl px-5 py-3 text-sm font-medium text-muted-foreground transition-colors hover:text-foreground"
          >
            {tile.title}
            <.icon
              name="arrow-right"
              class="size-4 transition-transform duration-(--motion-base) group-hover/name:translate-x-0.5 rtl:-scale-x-100 rtl:group-hover/name:-translate-x-0.5"
            />
          </.link>
        </li>
      </ul>
    </div>
    """
  end

  defp tiles(kind) do
    new = Nav.new()

    for {name, kinds, rows, show} <- @tiles do
      new? = name in new

      %{
        name: name,
        title: Registry.title(name),
        path: "/components/#{name}",
        rows: rows,
        show: show,
        example?: show not in [:colour, :payment, :booking, :chat, :stars],
        new: new?,
        phone: name in @phone,
        shown: kind == "all" or kind in kinds or (kind == "new" and new?)
      }
    end
  end

  defp row(2), do: "md:row-span-2"
  defp row(3), do: "md:row-span-3"
  defp row(4), do: "md:row-span-4"
  defp row(5), do: "md:row-span-5"
  defp row(6), do: "md:row-span-6"
  defp row(7), do: "md:row-span-7"
  defp row(8), do: "md:row-span-8"

  defp kinds do
    [
      %{value: "all", label: dgettext("pages", "All")},
      %{value: "new", label: dgettext("pages", "New")},
      %{value: "press", label: dgettext("pages", "Press")},
      %{value: "drag", label: dgettext("pages", "Drag")},
      %{value: "type", label: dgettext("pages", "Type")},
      %{value: "choose", label: dgettext("pages", "Choose")}
    ]
  end

  # ---------------------------------------------------------------------------
  # The pieces with a state of their own

  attr :id, :string, required: true
  attr :method, :string, required: true
  attr :phone, :string, required: true
  attr :error, :any, required: true
  attr :paid, :boolean, required: true
  attr :myself, :any, required: true

  defp payment(%{paid: true} = assigns) do
    ~H"""
    <.card class="w-full min-h-116 justify-center py-0 border-0 bg-transparent shadow-none">
      <.empty id={"#{@id}-paid"} role="status" class="border-0">
        <.empty_header>
          <.empty_media variant="icon"><.icon name="check" class="text-success" /></.empty_media>
          <.empty_title>{dgettext("pages", "Payment received")}</.empty_title>
          <.empty_description>
            {dgettext("pages", "TZS 84,000 for invoice 1042. This is a demo: no money moved.")}
          </.empty_description>
        </.empty_header>
        <.empty_content>
          <.button variant="outline" phx-click="pay_again" phx-target={@myself}>
            {dgettext("pages", "Pay again")}
          </.button>
        </.empty_content>
      </.empty>
    </.card>
    """
  end

  defp payment(assigns) do
    ~H"""
    <.card class="w-full min-h-116 gap-5 py-0 border-0 bg-transparent shadow-none">
      <.card_header class="px-0">
        <.card_title>{dgettext("pages", "Pay invoice 1042")}</.card_title>
        <.card_description>{dgettext("pages", "Due in 3 days")}</.card_description>
        <.card_action class="text-lg font-semibold tabular-nums">TZS 84,000</.card_action>
      </.card_header>
      <.card_content class="flex flex-1 flex-col px-0">
        <form
          id={"#{@id}-pay"}
          phx-change="pay_change"
          phx-submit="pay"
          phx-target={@myself}
          novalidate
          class="flex flex-1 flex-col gap-5"
        >
          <div role="radiogroup" aria-label={dgettext("pages", "How to pay")} class="grid gap-2">
            <label
              :for={{value, icon, title, note} <- methods()}
              class="flex cursor-pointer items-center gap-3 rounded-md border px-3 py-2.5 has-checked:border-primary has-checked:bg-accent"
            >
              <.page_icon :if={icon != "credit-card"} name={icon} />
              <.icon :if={icon == "credit-card"} name={icon} />
              <span class="grid flex-1 text-sm">
                <span class="font-medium">{title}</span>
                <span class="text-muted-foreground">{note}</span>
              </span>
              <.radio_group_item
                id={"#{@id}-pay-#{value}"}
                name="method"
                value={value}
                selected={@method}
              />
            </label>
          </div>
          <div :if={@method == "mobile"} class="grid gap-2">
            <.label for={"#{@id}-pay-phone"}>{dgettext("pages", "Phone number")}</.label>
            <.input
              id={"#{@id}-pay-phone"}
              name="phone"
              type="tel"
              value={@phone}
              placeholder="0700 000 000"
              aria-invalid={@error && "true"}
              aria-describedby={"#{@id}-pay-help"}
              class="border-transparent bg-muted/60 shadow-none"
            />
            <p
              id={"#{@id}-pay-help"}
              class={["text-sm", if(@error, do: "text-destructive", else: "text-muted-foreground")]}
            >
              {if @error,
                do: dgettext("pages", "Write a number of at least 9 digits."),
                else: dgettext("pages", "You approve it on your phone.")}
            </p>
          </div>
          <div :if={@method == "card"} class="grid grid-cols-2 gap-x-3 gap-y-2">
            <.label for={"#{@id}-pay-card"} class="col-span-2">
              {dgettext("pages", "Card number")}
            </.label>
            <.input
              id={"#{@id}-pay-card"}
              name="card"
              inputmode="numeric"
              autocomplete="off"
              placeholder="0000 0000 0000 0000"
              class="col-span-2"
            />
            <.input
              id={"#{@id}-pay-expiry"}
              name="expiry"
              autocomplete="off"
              placeholder={dgettext("pages", "MM / YY")}
              aria-label={dgettext("pages", "Expiry date")}
            />
            <.input
              id={"#{@id}-pay-cvc"}
              name="cvc"
              autocomplete="off"
              placeholder="CVC"
              aria-label={dgettext("pages", "Security code")}
            />
          </div>
          <dl :if={@method == "bank"} class="grid gap-2 rounded-lg bg-muted p-4 text-sm">
            <div class="flex justify-between gap-3">
              <dt class="text-muted-foreground">{dgettext("pages", "Account")}</dt>
              <dd class="font-medium tabular-nums">000 123 456 789</dd>
            </div>
            <div class="flex justify-between gap-3">
              <dt class="text-muted-foreground">{dgettext("pages", "Reference")}</dt>
              <dd class="font-medium tabular-nums">INV-1042</dd>
            </div>
          </dl>
          <.button type="submit" class="mt-auto w-full">{dgettext("pages", "Pay now")}</.button>
        </form>
      </.card_content>
    </.card>
    """
  end

  defp methods do
    [
      {"mobile", "smartphone", dgettext("pages", "Mobile money"),
       dgettext("pages", "From your phone")},
      {"card", "credit-card", dgettext("pages", "Card"), dgettext("pages", "Credit or debit")},
      {"bank", "landmark", dgettext("pages", "Bank transfer"), dgettext("pages", "1 to 2 days")}
    ]
  end

  # A day from today, as the calendar writes it.
  defp day(n), do: Date.utc_today() |> Date.add(n) |> Date.to_iso8601()

  attr :id, :string, required: true
  attr :day, :string, required: true
  attr :slot, :string, required: true
  attr :myself, :any, required: true

  defp booking(assigns) do
    ~H"""
    <.card class="w-full gap-4 py-0 border-0 bg-transparent shadow-none">
      <.card_header class="px-0">
        <.card_title>{dgettext("pages", "Book a visit")}</.card_title>
        <.card_description>{dgettext("pages", "Choose a day, then a time.")}</.card_description>
      </.card_header>
      <.card_content class="grid gap-4 px-0">
        <.calendar
          id={"#{@id}-day"}
          value={@day}
          month={day(0)}
          today={day(0)}
          min={day(0)}
          unavailable={Enum.map([5, 8, 12, 19], &day/1)}
          fixed_weeks
          on_change="day"
          target={@myself}
          class="mx-auto p-0"
        />
        <.toggle_group
          id={"#{@id}-slot"}
          type="single"
          variant="outline"
          size="sm"
          value={@slot}
          on_change="slot"
          target={@myself}
          label={dgettext("pages", "Time")}
          class="grid w-full grid-cols-3 gap-2"
        >
          <:item
            :for={time <- ~w(09:00 10:30 12:00 14:00 15:30 17:00)}
            value={time}
            class="rounded-md! border-s!"
          >
            {time}
          </:item>
        </.toggle_group>
        <.button class="w-full" disabled={is_nil(@slot)}>
          {if @slot,
            do: dgettext("pages", "Book %{time}", time: @slot),
            else: dgettext("pages", "Choose a time")}
        </.button>
      </.card_content>
    </.card>
    """
  end

  attr :id, :string, required: true
  attr :messages, :list, required: true
  attr :myself, :any, required: true

  defp chat(assigns) do
    ~H"""
    <.card class="w-full h-108 gap-0 py-0 border-0 bg-transparent shadow-none">
      <div class="flex items-center gap-3 border-b px-0 pb-4">
        <.avatar>
          <.avatar_fallback>{"HD"}</.avatar_fallback>
        </.avatar>
        <div class="min-w-0 flex-1">
          <p class="text-sm font-medium">{dgettext("pages", "Help desk")}</p>
          <p class="text-sm text-muted-foreground">
            {dgettext("pages", "Usually answers in minutes")}
          </p>
        </div>
        <.live_dot label={dgettext("pages", "Online")} />
      </div>
      <div class="min-h-0 flex-1">
        <.message_scroller id={"#{@id}-chat"}>
          <.message_scroller_viewport>
            <.message_scroller_content id={"#{@id}-chat-list"} class="gap-4 px-0 py-5">
              <.message_scroller_item
                :for={m <- @messages}
                id={"#{@id}-#{m.id}"}
                class="[content-visibility:visible]"
              >
                <.message align={if m.mine, do: "end", else: "start"}>
                  <.message_content>
                    <.bubble variant={if m.mine, do: "default", else: "muted"}>
                      <.bubble_content>{message_text(m.text)}</.bubble_content>
                    </.bubble>
                  </.message_content>
                </.message>
              </.message_scroller_item>
            </.message_scroller_content>
          </.message_scroller_viewport>
          <.message_scroller_button />
        </.message_scroller>
      </div>
      <form
        id={"#{@id}-chat-form"}
        phx-hook=".EmptyAfterSend"
        phx-submit="send"
        phx-target={@myself}
        class="pt-2 pb-2"
      >
        <.input_group>
          <.input_group_input
            id={"#{@id}-chat-text"}
            name="text"
            autocomplete="off"
            maxlength="200"
            placeholder={dgettext("pages", "Write a message")}
            aria-label={dgettext("pages", "Message")}
          />
          <.input_group_addon align="inline-end">
            <.input_group_button
              type="submit"
              variant="default"
              size="icon-xs"
              label={dgettext("pages", "Send")}
            >
              <.icon name="arrow-up" />
            </.input_group_button>
          </.input_group_addon>
        </.input_group>
      </form>
    </.card>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".EmptyAfterSend">
      // The server cannot empty a field that has the focus. LiveView reads the form first.
      export default {
        mounted() {
          const field = this.el.elements.text;
          this.el.addEventListener("submit", () => setTimeout(() => (field.value = "")));
          // A press on the send button leaves the focus in the field.
          this.el.querySelector("[type=submit]").addEventListener("mousedown", (e) => e.preventDefault());
        },
      };
    </script>
    """
  end

  defp first_messages do
    [
      %{id: "1", mine: false, text: :hello},
      %{id: "2", mine: true, text: :question},
      %{id: "3", mine: false, text: :answer},
      %{id: "4", mine: true, text: :thanks}
    ]
  end

  defp message_text(:hello), do: dgettext("pages", "Hello! How can we help today?")

  defp message_text(:question),
    do: dgettext("pages", "Can you bring my order on Friday instead of Thursday?")

  defp message_text(:answer),
    do: dgettext("pages", "Yes. Friday, between 9 and 12. We call when we are close.")

  defp message_text(:thanks), do: dgettext("pages", "Perfect, thank you.")

  defp message_text(:reply),
    do: dgettext("pages", "Got it. This answer came from the server, over LiveView.")

  defp message_text(text), do: text

  attr :id, :string, required: true
  attr :stars, :any, required: true
  attr :myself, :any, required: true

  defp feedback(assigns) do
    ~H"""
    <.card class="w-full gap-3 py-0 border-0 bg-transparent shadow-none">
      <.card_content class="grid justify-items-center gap-3 px-5 text-center">
        <p class="font-semibold">{dgettext("pages", "How was the visit?")}</p>
        <form id={"#{@id}-feedback"} phx-change="rate" phx-target={@myself}>
          <.rating
            id={"#{@id}-stars"}
            name="stars"
            value={@stars}
            label={dgettext("pages", "Stars")}
          />
        </form>
        <p role="status" class="text-sm text-muted-foreground">
          {if @stars,
            do: dgettext("pages", "Thank you for telling us."),
            else: dgettext("pages", "One tap is enough.")}
        </p>
      </.card_content>
    </.card>
    """
  end
end
