defmodule MojaUI.Components.PhoneInput do
  @moduledoc """
  A phone number with a searchable country list, shown in groups and sent in the international form.

  It is made of a `popover` with a `command` for the country, and a colocated
  hook (`.PhoneInput`) for the number. The box is `input`'s: `h-9`,
  `rounded-md`, a 1 px border.

      <.field :let={c} field={@form[:phone]} label="Phone number">
        <.phone_input {c} />
      </.field>

  `variant` is the look of the box: `outline` (a border, the default), `filled` (a
  grey ground) or `underline` (one line below). `size` is `sm`, `default` or `lg`.
  The names are the same on `input`, `textarea`, `native_select`, `number_input`,
  `password_input` and `phone_input`, so the fields of one form can match.

  ## The country

  `default_country` (a two letter code, `"TZ"`, so `+255`) is chosen while the
  field is empty and listed first. A host changes it once with
  `config :moja_ui, defaults: [country: "KE"]`, or per field. `countries` limits
  the list, in your order. The list holds the countries of East Africa and the
  ones people there call most; it is a small table in this component, so add to
  it in your copy. It has no flags.

  ## What the server receives

  The value is E.164 (`"+255712345678"`), carried by an `<input hidden>` with
  the field's name, so `phx-change` and submit receive it, and
  `Phoenix.LiveViewTest`'s `form/3` can set it. The number a person types may
  start with the local `0`, or with `+` and the country code, which picks the
  country. A number of an impossible length for its country is sent as `""`;
  the control says what is wrong under the box and marks itself invalid for
  the browser, so the form is not submitted with it. The length is checked, not
  whether the number exists.

  ## Names

  The number field has the `id` you give, so a `<label for>` names it. The
  country button is named "Country code" and then the code and the country.

  ## The server owns the value

  `value` reaches the page through `data-moja-value` and is written into the
  field without an event, so there is no echo. The field is otherwise left alone
  by patches, so what a person typed stays.

  ## Keyboard

  Pattern: Combobox

  | Key | Action |
  |---|---|
  | `Enter`, `Space` | On the country button: opens the list, with the search field focused |
  | Printable characters | In the search field: filters the countries by name or code |
  | `ArrowDown`, `ArrowUp` | Moves the highlight to the next or the previous country |
  | `Enter` | Chooses the highlighted country and moves to the number |
  | `Escape` | Closes the list and returns focus to the button |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Command
  import MojaUI.Components.Popover
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "phone_input"
  @default_size MojaUI.default(:size, "default")
  @default_country MojaUI.default(:country, "TZ")

  # The country's popover and trigger have no box of their own once they are
  # defined; without one before that too, the button keeps its height.
  @box [
    base:
      "flex w-full min-w-0 items-center overflow-hidden rounded-md border border-input " <>
        "bg-transparent shadow-xs transition-[color,box-shadow] " <>
        "motion-reduce:transition-none dark:bg-input/30 " <>
        "has-[input:focus-visible]:ring-[1.5px] has-[input:focus-visible]:ring-inset " <>
        "has-[input:focus-visible]:ring-ring " <>
        "has-[input[aria-invalid=true]]:border-destructive " <>
        "has-[input[aria-invalid=true]]:ring-destructive/20 " <>
        "has-[input[aria-invalid=true]:focus-visible]:ring-destructive " <>
        "dark:has-[input[aria-invalid=true]]:ring-destructive/40 " <>
        "data-[disabled=true]:cursor-not-allowed data-[disabled=true]:opacity-50 " <>
        "[&_ui-popover]:contents [&_ui-popover-trigger]:contents",
    variants: [
      variant: %{
        "outline" => "",
        "filled" => "border-transparent bg-muted shadow-none dark:bg-input/50",
        "underline" =>
          "rounded-b-none border-x-0 border-t-0 border-muted-foreground shadow-none dark:bg-transparent"
      },
      size: %{"default" => "h-9", "sm" => "h-8", "lg" => "h-10"}
    ],
    defaults: [variant: "outline", size: @default_size]
  ]

  @field_class "h-full w-full min-w-0 bg-transparent px-3 py-1 text-base tabular-nums " <>
                 "outline-none selection:bg-primary selection:text-primary-foreground " <>
                 "placeholder:text-muted-foreground disabled:pointer-events-none " <>
                 "disabled:cursor-not-allowed md:text-sm"

  attr :id, :string,
    default: nil,
    doc: "The number field's id, so a `<label for>` names it. Required unless `field` is given."

  attr :field, Phoenix.HTML.FormField,
    default: nil,
    doc: "A form field (`@form[:phone]`): gives the id, name, value and errors."

  attr :name, :string, default: nil, doc: "The name the number is sent under."

  attr :value, :any, default: nil, doc: ~s|The number in E.164 (`"+255712345678"`), or `nil`.|

  attr :default_country, :string,
    default: @default_country,
    doc: "The two letter code chosen while the field is empty, and listed first."

  attr :countries, :list,
    default: nil,
    doc: "The two letter codes to list, in order. All of the component's when left out."

  attr :variant, :string,
    default: "outline",
    values: ~w(outline filled underline),
    doc:
      "The look of the box: `outline` has a border, `filled` a grey ground and `underline` " <>
        "one line below. The same names on every text field."

  attr :size, :string,
    default: @default_size,
    values: ~w(default sm lg),
    doc: "`default` is `h-9` (36 px), `sm` is `h-8` and `lg` is `h-10`."

  attr :disabled, :boolean, default: false
  attr :required, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged into the classes of the box."

  attr :rest, :global,
    include: ~w(autofocus form placeholder readonly),
    doc: "Spread on the number field: `placeholder`, `aria-*`, `phx-*`."

  def phone_input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, if(is_nil(assigns.value), do: field.value, else: assigns.value))
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> phone_input()
  end

  def phone_input(%{id: nil}) do
    raise ArgumentError, "phone_input needs an `id` (or a `field`), so a label can name it"
  end

  def phone_input(assigns) do
    list = list(assigns.countries, assigns.default_country)
    value = to_string(assigns.value)
    {country, national} = parse(value, list)
    {aria, rest} = Map.split(assigns.rest, [:"aria-describedby", :"aria-invalid"])

    messages = %{
      one: dgettext("moja_ui", "Numbers in %{country} have %{count} digits.", placeholders()),
      range:
        dgettext(
          "moja_ui",
          "Numbers in %{country} have %{min} to %{max} digits.",
          placeholders()
        ),
      unknown: dgettext("moja_ui", "That country code is not in the list.")
    }

    assigns =
      assigns
      |> assign(:list, list)
      |> assign(:country, country)
      |> assign(:shown, group(national, country))
      |> assign(:value, value)
      |> assign(:rest, rest)
      |> assign(:describedby, aria[:"aria-describedby"])
      |> assign(:invalid, aria[:"aria-invalid"] in ["true", true])
      |> assign(:messages, messages)
      |> assign(:box_class, cn([variants(@box, assigns), assigns.class]))
      |> assign(:field_class, @field_class)
      |> assign(:picker, "#{assigns.id}-country")
      |> assign(
        :number_id,
        "#{assigns.id}-number-#{:erlang.phash2({assigns.name, assigns.required})}"
      )

    ~H"""
    <div
      id={"#{@id}-root"}
      phx-hook=".PhoneInput"
      data-slot="phone-input"
      data-moja-value={@value}
      data-default-country={@default_country}
      data-countries={JSON.encode!(@list)}
      data-messages={JSON.encode!(@messages)}
      data-disabled={@disabled && "true"}
      data-invalid={@invalid && "true"}
      data-describedby={@describedby}
      class="grid w-full gap-1.5"
    >
      <div data-disabled={@disabled && "true"} class={@box_class}>
        <.popover id={@picker} data-phone-picker>
          <.popover_trigger
            for={@picker}
            variant="ghost"
            {%{disabled: @disabled}}
            class="h-full shrink-0 gap-1 rounded-e-none border-e border-input px-3 font-normal tabular-nums"
          >
            <span class="sr-only">{dgettext("moja_ui", "Country code")}</span>
            <span
              id={"#{@id}-code-#{:erlang.phash2(@country.iso)}"}
              phx-update="ignore"
              dir="ltr"
              data-phone-code
            >
              <span data-phone-dial>+{@country.dial}</span>
              <span class="sr-only" data-phone-name>{@country.name}</span>
            </span>
            <.icon name="chevron-down" class="size-4 opacity-50" />
          </.popover_trigger>
          <.popover_content
            for={@picker}
            class="w-64 p-0"
            aria-label={dgettext("moja_ui", "Country code")}
            {%{"initial-focus" => "input"}}
          >
            <.command id={"#{@id}-list"}>
              <.command_input
                for={"#{@id}-list"}
                label={dgettext("moja_ui", "Search countries")}
                placeholder={dgettext("moja_ui", "Search countries")}
              />
              <.command_empty for={"#{@id}-list"} />
              <.command_list for={"#{@id}-list"} class="max-h-60">
                <.command_item
                  :for={country <- @list}
                  for={"#{@id}-list"}
                  value={country.iso}
                  label={"#{country.name} +#{country.dial}"}
                  keywords={"#{country.iso} #{country.dial}"}
                >
                  <span class="truncate">{country.name}</span>
                  <span class="ms-auto text-muted-foreground tabular-nums" dir="ltr">
                    +{country.dial}
                  </span>
                </.command_item>
              </.command_list>
            </.command>
          </.popover_content>
        </.popover>
        <div id={@number_id} phx-update="ignore" class="h-full min-w-0 flex-1">
          <input
            type="tel"
            id={@id}
            dir="ltr"
            inputmode="tel"
            autocomplete="tel-national"
            value={@shown}
            disabled={@disabled}
            required={@required}
            aria-invalid={@invalid && "true"}
            aria-describedby={@describedby}
            data-phone-number
            class={[@field_class, @size == "lg" && "md:text-base", "rtl:text-end"]}
            {@rest}
          />
          <input
            type="text"
            hidden
            id={"#{@id}-value"}
            name={@name}
            value={@value}
            disabled={@disabled}
            data-phone-value
          />
        </div>
      </div>
      <p
        id={"#{@id}-problem"}
        phx-update="ignore"
        hidden
        class="text-sm text-destructive"
        aria-live="polite"
      >
      </p>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".PhoneInput">
      // The number is typed into a plain field, shown in groups; the hidden
      // input holds E.164 and tells the form with a real `input` event.
      const digitsOf = (text) => text.replace(/\D/g, "");

      // "712345678" as "712 345 678": the country's groups, the rest together.
      const group = (national, country) => {
        const trunk = country.trunk && national.startsWith("0") ? "0" : "";
        let rest = national.slice(trunk.length);
        const out = [];
        for (const size of country.groups) {
          if (!rest) break;
          out.push(rest.slice(0, size));
          rest = rest.slice(size);
        }
        if (rest) out.push(rest);
        return trunk + out.join(" ");
      };

      export default {
        mounted() {
          this.sent = new Map();
          this.left = false;
          this.unknown = false;
          this.server = this.el.dataset.mojaValue || "";
          this.countries = JSON.parse(this.el.dataset.countries);
          this.country = this.find(this.el.dataset.defaultCountry);
          this.load(this.server);

          this.el.addEventListener("input", (e) => {
            if (e.target.matches("[data-phone-value]")) return;
            // The number and the search have no name: a form does not hear them.
            e.stopPropagation();
            if (e.target.matches("[data-phone-number]")) this.typed(e.target);
          });
          this.el.addEventListener("change", (e) => {
            if (!e.target.matches("[data-phone-value]")) e.stopPropagation();
          });
          this.el.addEventListener("focusout", (e) => {
            if (!this.el.contains(e.relatedTarget)) this.leave();
          });
          this.el.addEventListener("moja:select", (e) => this.choose(e.detail.value));
          this.watchPresses();
          this.sync();
        },

        // The line with the reason moves what is under the box. Shown while a
        // button there is still pressed, it would take the button from under
        // the pointer, so it waits for the press to end.
        leave() {
          const show = () => {
            this.left = true;
            this.sync();
          };
          if (!this.pressing) return show();
          window.addEventListener("pointerup", () => setTimeout(show), { once: true });
        },

        // A submit the browser refused: say why, and go to the box.
        refuse(input) {
          this.left = true;
          this.sync();
          const first = [...(input.form?.elements || [])].find((el) => el.willValidate && !el.validity.valid);
          if (first === input) input.focus();
        },

        watchPresses() {
          this.press = (e) => (this.pressing = e.type === "pointerdown");
          for (const type of ["pointerdown", "pointerup", "pointercancel"]) window.addEventListener(type, this.press, true);
          this.el.addEventListener("invalid", (e) => this.refuse(e.target), true);
        },

        destroyed() {
          for (const type of ["pointerdown", "pointerup", "pointercancel"]) window.removeEventListener(type, this.press, true);
        },

        updated() {
          this.countries = JSON.parse(this.el.dataset.countries);
          this.country = this.find(this.country.iso);
          const server = this.el.dataset.mojaValue || "";
          if (server !== this.server) {
            this.server = server;
            const at = this.sent.get(server);
            const echo = at !== undefined && Date.now() - at < 3000;
            if (server !== this.hidden().value && !echo) {
              this.sent.clear();
              this.left = false;
              this.load(server);
            }
          }
          this.sync();
        },

        number() {
          return this.el.querySelector("[data-phone-number]");
        },
        hidden() {
          return this.el.querySelector("[data-phone-value]");
        },
        find(iso) {
          return this.countries.find((c) => c.iso === iso) || this.countries[0];
        },

        // The country a "+255…" starts with: the longest code, and of those the
        // one already chosen.
        match(digits) {
          const found = this.countries.filter((c) => digits.startsWith(c.dial));
          const longest = Math.max(0, ...found.map((c) => c.dial.length));
          const best = found.filter((c) => c.dial.length === longest);
          return best.find((c) => c.iso === this.country.iso) || best[0];
        },

        load(value) {
          this.unknown = false;
          let national = "";
          if (value) {
            const country = this.match(digitsOf(value));
            if (value.startsWith("+") && country) {
              this.country = country;
              national = digitsOf(value).slice(country.dial.length);
            } else national = digitsOf(value);
          }
          this.number().value = group(national, this.country);
          this.hidden().value = value;
        },

        typed(input) {
          const text = input.value;
          const caret = input.selectionStart ?? text.length;
          let before = digitsOf(text.slice(0, caret)).length;
          let digits = digitsOf(text);
          const plus = text.trim().startsWith("+");
          this.unknown = false;

          if (plus || digits.startsWith("00")) {
            const skip = plus ? 0 : 2;
            const rest = digits.slice(skip);
            const country = this.match(rest);
            if (!country) {
              // Still typing the code, or one that is not listed.
              this.unknown = rest.length >= 3 && !this.countries.some((c) => c.dial.startsWith(rest));
              return this.commit();
            }
            this.country = country;
            digits = rest.slice(country.dial.length);
            before = Math.max(0, before - skip - country.dial.length);
          } else if (!digits.startsWith("0") && digits.length > this.country.max) {
            // The country code typed without its "+": "255 712 345 678".
            for (const country of [this.country, this.find(this.el.dataset.defaultCountry)]) {
              if (!digits.startsWith(country.dial)) continue;
              const rest = digits.slice(country.dial.length);
              const length = rest.length - (country.trunk && rest.startsWith("0") ? 1 : 0);
              if (length < country.min || length > country.max) continue;
              this.country = country;
              digits = rest;
              before = Math.max(0, before - country.dial.length);
              break;
            }
          }

          digits = digits.slice(0, 15);
          const shown = group(digits, this.country);
          if (shown !== text) {
            input.value = shown;
            let at = 0;
            for (let seen = 0; at < shown.length && seen < before; at++) if (/\d/.test(shown[at])) seen++;
            input.setSelectionRange(at, at);
          }
          this.commit();
        },

        choose(iso) {
          const country = this.find(iso);
          const digits = digitsOf(this.number().value);
          this.country = country;
          this.unknown = false;
          this.number().value = group(digits, country);
          this.commit();
          this.el
            .querySelector("[data-phone-picker]")
            .dispatchEvent(new CustomEvent("moja:close", { bubbles: true }));
          setTimeout(() => this.number().focus(), 50);
        },

        compose() {
          if (this.unknown) return { value: "", problem: "unknown" };
          let digits = digitsOf(this.number().value);
          // Text with no digit in it, such as a lone "+", is not an empty box.
          if (digits === "") {
            return this.number().value.trim() === "" ? { value: "" } : { value: "", problem: "length", short: true };
          }
          if (this.country.trunk && digits.startsWith("0")) digits = digits.slice(1);
          const { min, max, dial } = this.country;
          if (digits.length < min) return { value: "", problem: "length", short: true };
          if (digits.length > max) {
            // Still on the way to a code typed without its "+".
            const short = digits.startsWith(dial) && digits.length - dial.length < min;
            return { value: "", problem: "length", short };
          }
          return { value: `+${dial}${digits}` };
        },

        commit() {
          const { value } = this.compose();
          const hidden = this.hidden();
          if (hidden.value !== value) {
            hidden.value = value;
            this.sent.set(value, Date.now());
            hidden.dispatchEvent(new Event("input", { bubbles: true }));
          }
          this.sync();
        },

        message(found) {
          const messages = JSON.parse(this.el.dataset.messages);
          if (found.problem === "unknown") return messages.unknown;
          if (found.problem !== "length") return "";
          const { min, max, name } = this.country;
          return (min === max ? messages.one : messages.range)
            .replace("{country}", name)
            .replace("{count}", min)
            .replace("{min}", min)
            .replace("{max}", max);
        },

        sync() {
          const found = this.compose();
          const message = this.message(found);
          // Too short is not an error while the person is still typing.
          const show = message !== "" && (this.left || !found.short);
          const line = this.el.querySelector(`#${this.number().id}-problem`);
          line.textContent = show ? message : "";
          line.hidden = !show;

          const disabled = this.el.dataset.disabled === "true";
          const input = this.number();
          input.disabled = disabled;
          input.setCustomValidity(message);
          if (this.el.dataset.invalid === "true" || show) input.setAttribute("aria-invalid", "true");
          else input.removeAttribute("aria-invalid");
          const described = [this.el.dataset.describedby, show && line.id].filter(Boolean).join(" ");
          if (described) input.setAttribute("aria-describedby", described);
          else input.removeAttribute("aria-describedby");
          this.hidden().disabled = disabled;

          this.el.querySelector("[data-phone-dial]").textContent = `+${this.country.dial}`;
          this.el.querySelector("[data-phone-name]").textContent = this.country.name;
        },
      };
    </script>
    """
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")

  defp placeholders, do: [country: "{country}", count: "{count}", min: "{min}", max: "{max}"]

  # --- The countries -----------------------------------------------------------

  # {code, name, dialling code, fewest digits, most digits, groups, trunk "0"}.
  # The digits are those after the dialling code, without the local "0".
  defp table do
    [
      {"TZ", dgettext("moja_ui", "Tanzania"), "255", 9, 9, [3, 3, 3], true},
      {"KE", dgettext("moja_ui", "Kenya"), "254", 9, 9, [3, 3, 3], true},
      {"UG", dgettext("moja_ui", "Uganda"), "256", 9, 9, [3, 3, 3], true},
      {"RW", dgettext("moja_ui", "Rwanda"), "250", 9, 9, [3, 3, 3], true},
      {"BI", dgettext("moja_ui", "Burundi"), "257", 8, 8, [2, 2, 2, 2], false},
      {"CD", dgettext("moja_ui", "DR Congo"), "243", 9, 9, [3, 3, 3], true},
      {"ZM", dgettext("moja_ui", "Zambia"), "260", 9, 9, [2, 3, 4], true},
      {"MW", dgettext("moja_ui", "Malawi"), "265", 7, 9, [3, 3, 3], true},
      {"MZ", dgettext("moja_ui", "Mozambique"), "258", 8, 9, [2, 3, 4], false},
      {"SS", dgettext("moja_ui", "South Sudan"), "211", 9, 9, [3, 3, 3], true},
      {"ET", dgettext("moja_ui", "Ethiopia"), "251", 9, 9, [2, 3, 4], true},
      {"SO", dgettext("moja_ui", "Somalia"), "252", 7, 9, [3, 3, 3], false},
      {"ZA", dgettext("moja_ui", "South Africa"), "27", 9, 9, [2, 3, 4], true},
      {"NG", dgettext("moja_ui", "Nigeria"), "234", 8, 10, [3, 3, 4], true},
      {"GH", dgettext("moja_ui", "Ghana"), "233", 9, 9, [2, 3, 4], true},
      {"EG", dgettext("moja_ui", "Egypt"), "20", 9, 10, [3, 3, 4], true},
      {"AE", dgettext("moja_ui", "United Arab Emirates"), "971", 8, 9, [2, 3, 4], true},
      {"SA", dgettext("moja_ui", "Saudi Arabia"), "966", 8, 9, [2, 3, 4], true},
      {"IN", dgettext("moja_ui", "India"), "91", 10, 10, [5, 5], true},
      {"PK", dgettext("moja_ui", "Pakistan"), "92", 9, 10, [3, 7], true},
      {"CN", dgettext("moja_ui", "China"), "86", 10, 11, [3, 4, 4], true},
      {"JP", dgettext("moja_ui", "Japan"), "81", 9, 10, [2, 4, 4], true},
      {"TR", dgettext("moja_ui", "Turkey"), "90", 10, 10, [3, 3, 4], true},
      {"GB", dgettext("moja_ui", "United Kingdom"), "44", 9, 10, [4, 6], true},
      {"DE", dgettext("moja_ui", "Germany"), "49", 6, 11, [3, 4, 4], true},
      {"FR", dgettext("moja_ui", "France"), "33", 9, 9, [1, 2, 2, 2, 2], true},
      {"NL", dgettext("moja_ui", "Netherlands"), "31", 9, 9, [1, 4, 4], true},
      {"BE", dgettext("moja_ui", "Belgium"), "32", 8, 9, [3, 2, 2, 2], true},
      {"SE", dgettext("moja_ui", "Sweden"), "46", 7, 9, [2, 3, 2, 2], true},
      {"US", dgettext("moja_ui", "United States"), "1", 10, 10, [3, 3, 4], false},
      {"CA", dgettext("moja_ui", "Canada"), "1", 10, 10, [3, 3, 4], false}
    ]
  end

  # The countries to list: the host's codes in its order, or the whole table
  # with the default country first.
  defp list(codes, default) do
    all =
      for {iso, name, dial, min, max, groups, trunk} <- table() do
        %{iso: iso, name: name, dial: dial, min: min, max: max, groups: groups, trunk: trunk}
      end

    by_code = Map.new(all, &{&1.iso, &1})

    fetch = fn code ->
      Map.get(by_code, code) ||
        raise ArgumentError, "phone_input does not know the country #{inspect(code)}"
    end

    if codes do
      Enum.map(codes, fetch)
    else
      first = fetch.(default)
      [first | List.delete(all, first)]
    end
  end

  # The country and the digits after its code, for an E.164 value.
  defp parse("+" <> digits, list) do
    case list
         |> Enum.filter(&String.starts_with?(digits, &1.dial))
         |> Enum.max_by(&String.length(&1.dial), fn -> nil end) do
      nil -> {hd(list), digits}
      country -> {country, String.replace_prefix(digits, country.dial, "")}
    end
  end

  defp parse(other, list), do: {hd(list), String.replace(other, ~r/\D/, "")}

  defp group("", _country), do: ""

  defp group(national, country) do
    {trunk, rest} =
      case national do
        "0" <> rest -> if country.trunk, do: {"0", rest}, else: {"", national}
        _ -> {"", national}
      end

    {groups, rest} =
      Enum.reduce(country.groups, {[], rest}, fn size, {out, rest} ->
        case String.split_at(rest, size) do
          {"", _} -> {out, rest}
          {part, rest} -> {[part | out], rest}
        end
      end)

    groups = if rest == "", do: groups, else: [rest | groups]
    trunk <> (groups |> Enum.reverse() |> Enum.join(" "))
  end
end
