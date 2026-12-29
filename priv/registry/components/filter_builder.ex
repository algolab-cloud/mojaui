defmodule MojaUI.Components.FilterBuilder do
  @moduledoc """
  Filters that a person puts together: a field, an operator and a value, one step after the other.

  Built on `popover` (`import "moja_ui/popover"`), with a small colocated hook for the steps.

      <.filter_builder id="invoices-filter" fields={fields()} value={@filter} on_change="filter" />

      def fields do
        [
          %{id: "tenant", label: "Tenant", type: "text"},
          %{id: "status", label: "Status", type: "select", options: [{"Paid", "paid"}, {"Overdue", "overdue"}]},
          %{id: "amount", label: "Amount", type: "number"},
          %{id: "due", label: "Due date", type: "date"}
        ]
      end

  "Add filter" asks for the field, then the operator, then the value. Every filter becomes a chip: a press
  on it changes it, the cross removes it. With two filters or more a list says whether all
  of them must match, or any.

  Where a filter is one fixed choice, `filter_chip` is simpler.

  ## The event

  Each change sends one event with everything there is, as plain data:

      %{
        "id" => "invoices-filter",
        "match" => "all",
        "filters" => [
          %{"id" => "f1", "field" => "status", "operator" => "any_of", "value" => ["paid", "overdue"]},
          %{"id" => "f2", "field" => "amount", "operator" => "between", "value" => ["100", "500"]}
        ]
      }

  It comes from a browser, so `cast/2` it first. That drops a filter with a field, an operator, an
  option, a number or a date that is not yours, and puts a range the right way round. What it
  returns is the `value` to keep, to put in the URL, or to turn into a query:

      def handle_event("filter", params, socket) do
        {:noreply, assign(socket, :filter, cast(params, fields()))}
      end

      defp where(query, %{"field" => "status", "operator" => "any_of", "value" => list}),
        do: from(i in query, where: i.status in ^list)

  The chips are what the server holds. A filter it leaves out is not shown.

  ## Fields

  A field is a map with `:id`, `:label` and `:type` (`text`, `number`, `date`, `select` or `boolean`), and
  if you like:

  - `:options` for `select`: texts, or `{label, value}`
  - `:operators`: the ones to offer, instead of all that fit the type
  - `:icon`: the name of an icon
  - `:unit`: a text after a number, such as a currency
  - `:format`: a function that writes a number or a date on the chip

  The operators are `is`, `is_not`, `contains`, `not_contains`, `starts_with`, `more`, `less`, `before`,
  `after`, `between` (two values), `any_of`, `none_of` (a list), `empty` and `not_empty` (no value).

  ## Keyboard

  Pattern: Dialog (non-modal)

  | Key | Action |
  |---|---|
  | `Enter`, `Space` | On a chip or on "Add filter": opens the steps. On a choice: takes it |
  | `ArrowDown`, `ArrowUp` | Moves through the choices of a step |
  | `Enter` | In a value: applies the filter |
  | `Delete`, `Backspace` | On a chip: removes the filter |
  | `Escape` | Closes the steps, with no change |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Checkbox, only: [checkbox: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.NativeSelect, only: [native_select: 1]
  import MojaUI.Components.Popover, only: [popover: 1, popover_content: 1, popover_trigger: 1]

  @moja_ui_name "filter_builder"

  @operators %{
    "text" => ~w(contains not_contains is is_not starts_with empty not_empty),
    "number" => ~w(is is_not more less between empty not_empty),
    "date" => ~w(is before after between empty not_empty),
    "select" => ~w(is is_not any_of none_of empty not_empty),
    "boolean" => ~w(is)
  }

  @types Map.keys(@operators)

  # How many values an operator takes.
  @kinds %{
    "between" => "two",
    "any_of" => "many",
    "none_of" => "many",
    "empty" => "none",
    "not_empty" => "none"
  }

  @most 50
  @long 8

  @choice "flex min-h-8 w-full cursor-default items-center gap-2 rounded-sm px-2 py-1 text-start text-sm " <>
            "outline-hidden hover:bg-accent hover:text-accent-foreground " <>
            "focus-visible:bg-accent focus-visible:text-accent-foreground [&[hidden]]:hidden"

  attr :id, :string, required: true

  attr :fields, :list,
    required: true,
    doc: "The fields that can be filtered, as maps. See \"Fields\"."

  attr :value, :map,
    default: %{},
    doc: ~s(What `cast/2` returned: `%{"match" => "all", "filters" => [...]}`.)

  attr :on_change, :any,
    required: true,
    doc:
      "Event name or `%JS{}`; receives all the filters and `match`, after every change. See \"The event\"."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."

  attr :size, :string,
    default: "default",
    values: ~w(sm default),
    doc: "The height of the chips: 28 or 32 px."

  attr :match, :boolean,
    default: true,
    doc: "Offers \"all\" or \"any\" when there are two filters or more."

  attr :clearable, :boolean, default: true, doc: "Adds a button that takes all filters away."

  attr :add_text, :string,
    default: nil,
    doc: "The text of the button. Defaults to the translated \"Add filter\"."

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Defaults to the translated \"Filters\"."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global

  def filter_builder(assigns) do
    fields = Enum.map(assigns.fields, &field!/1)
    value = cast(assigns.value, assigns.fields)
    by_id = Map.new(fields, &{&1.id, &1})

    chips =
      for filter <- value["filters"] do
        field = by_id[filter["field"]]
        shown = shown(field, filter)

        %{
          id: "#{assigns.id}-#{filter["id"]}",
          filter: filter,
          field: field,
          operator: operator(filter["operator"]),
          shown: shown
        }
      end

    assigns =
      assigns
      |> assign(:field_list, fields)
      |> assign(:chips, chips)
      |> assign(:state, value)
      |> assign(:height, if(assigns.size == "sm", do: "h-7 text-xs", else: "h-8 text-sm"))
      |> assign(:change, to_js(assigns.on_change, assigns.target))

    ~H"""
    <div
      id={@id}
      role="group"
      phx-hook=".FilterBuilder"
      aria-label={@label || dgettext("moja_ui", "Filters")}
      data-slot="filter-builder"
      data-state={JSON.encode!(@state)}
      data-on-change={@change}
      class={cn(["flex flex-wrap items-center gap-2", @class])}
      {@rest}
    >
      <%!-- Each in a box of its own: a node that is put in front of "Add filter" would make
      LiveView move that button, and a button that is moved loses the focus. --%>
      <div class="contents">
        <.native_select
          :if={@match and length(@chips) > 1}
          id={"#{@id}-match"}
          size="sm"
          data-match
          value={@state["match"]}
          disabled={@disabled}
          options={[
            {dgettext("moja_ui", "All of these"), "all"},
            {dgettext("moja_ui", "Any of these"), "any"}
          ]}
          aria-label={dgettext("moja_ui", "How the filters are put together")}
          wrapper_class="w-auto"
          class={["ps-2.5 pe-8", @height]}
        />
      </div>
      <div class="contents">
        <fieldset
          :for={chip <- @chips}
          :key={chip.id}
          id={"#{chip.id}-chip"}
          disabled={@disabled}
          data-chip={chip.filter["id"]}
          data-slot="filter-builder-chip"
          class={[
            "inline-flex max-w-full items-stretch rounded-sm border border-input bg-background disabled:opacity-50",
            @height
          ]}
        >
          <.popover id={chip.id}>
            <.popover_trigger
              for={chip.id}
              variant="ghost"
              size="sm"
              class="h-full min-w-0 shrink gap-1.5 rounded-sm rounded-e-none px-2.5 text-[length:inherit] font-normal"
            >
              <.icon
                :if={chip.field.icon}
                name={chip.field.icon}
                class="size-3.5 text-muted-foreground"
              />
              <span class="font-medium">{chip.field.label}</span>
              <span class="text-muted-foreground">{chip.operator}</span>
              <span :if={chip.shown} class="truncate">{chip.shown}</span>
            </.popover_trigger>
            <.popover_content for={chip.id} class="w-64 p-0">
              <.steps
                id={chip.id}
                fields={[chip.field]}
                filter={chip.filter}
              />
            </.popover_content>
          </.popover>
          <button
            type="button"
            data-remove
            aria-label={
              dgettext("moja_ui", "Remove filter %{label}: %{value}",
                label: chip.field.label,
                value: chip.shown || chip.operator
              )
            }
            class="flex w-7 shrink-0 items-center justify-center rounded-sm rounded-s-none border-s border-input text-muted-foreground transition-colors hover:bg-accent hover:text-foreground"
          >
            <.icon name="x" class="size-3.5" />
          </button>
        </fieldset>
      </div>
      <fieldset disabled={@disabled} class="contents">
        <.popover id={"#{@id}-add"}>
          <.popover_trigger
            for={"#{@id}-add"}
            variant="outline"
            size="sm"
            class={["border-dashed font-normal", @height]}
          >
            <.icon name="plus" />{@add_text || dgettext("moja_ui", "Add filter")}
          </.popover_trigger>
          <.popover_content for={"#{@id}-add"} class="w-64 p-0">
            <.steps id={"#{@id}-add"} fields={@field_list} filter={nil} />
          </.popover_content>
        </.popover>
        <.button
          :if={@clearable and @chips != []}
          id={"#{@id}-clear"}
          variant="ghost"
          size="sm"
          data-clear
          class={["font-normal text-muted-foreground", @height]}
        >
          {dgettext("moja_ui", "Clear filters")}
        </.button>
      </fieldset>
      <span role="status" class="sr-only">
        {dgettext("moja_ui", "Filters in force: %{count}", count: length(@chips))}
      </span>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".FilterBuilder">
      // Walks through the steps and sends the whole list after a change. The chips are the
      // server's: nothing is drawn here. What was sent and not yet answered is the ground for
      // the next change, so two quick ones do not undo each other.
      const LOCK = "data-phx-ref-lock";

      export default {
        mounted() {
          this.state = this.server();
          this.el.addEventListener("click", (e) => this.click(e));
          this.el.addEventListener("keydown", (e) => this.key(e));
          // The fields in the steps are nobody else's: a form around it must not hear them.
          for (const type of ["input", "change"])
            this.el.addEventListener(type, (e) => {
              e.stopPropagation();
              if (type === "input" && e.target.matches("[data-search]")) this.search(e.target);
              else if (type === "input") e.target.removeAttribute("aria-invalid");
              else if (e.target.matches("[data-match]"))
                this.send({ ...this.state, match: e.target.value });
            });
          this.el.addEventListener("beforetoggle", (e) => this.toggled(e, true), true);
          this.el.addEventListener("toggle", (e) => this.toggled(e, false), true);
          this.el.addEventListener("moja:open-change", (e) => e.detail.open && this.again(e.target));
          this.answers = new MutationObserver(() => this.answered());
          this.answers.observe(this.el, { attributeFilter: [LOCK] });
        },

        updated() {
          this.answered();
          // Steps that were made anew while their box is open start again.
          for (const steps of this.el.querySelectorAll("[data-steps]"))
            if (!steps.at && steps.checkVisibility()) this.start(steps);
          if (this.gone === undefined) return;
          // The button with the focus went with its filter: the next one gets it.
          const chips = this.chips();
          if (chips.length < this.count) {
            const next = chips[Math.min(this.gone, chips.length - 1)];
            const add = this.el.querySelector(`[id="${this.el.id}-add-trigger-button"]`);
            (next?.querySelector("button") ?? add).focus();
            this.gone = undefined;
          }
        },

        destroyed() {
          this.answers.disconnect();
        },

        server() {
          return JSON.parse(this.el.dataset.state);
        },

        answered() {
          if (this.el.hasAttribute(LOCK)) return;
          this.state = this.server();
          const match = this.el.querySelector("[data-match]");
          if (match) match.value = this.state.match;
        },

        chips() {
          return [...this.el.querySelectorAll("[data-chip]")];
        },

        send(state) {
          this.state = state;
          const value = { id: this.el.id, match: state.match, filters: state.filters };
          const ops = JSON.parse(this.el.dataset.onChange).map(([op, args]) =>
            op === "push" ? [op, { ...args, value: { ...args.value, ...value } }] : [op, args],
          );
          this.js().exec(JSON.stringify(ops));
        },

        remove(chip) {
          const chips = this.chips();
          this.gone = chips.indexOf(chip);
          this.count = chips.length;
          const filters = this.state.filters.filter((f) => f.id !== chip.dataset.chip);
          this.send({ ...this.state, filters });
        },

        click(e) {
          const at = (selector) => e.target.closest(selector);
          if (at("[data-remove]")) return this.remove(at("[data-chip]"));
          if (at("[data-clear]")) {
            this.gone = 0;
            this.count = this.chips().length;
            return this.send({ ...this.state, filters: [] });
          }
          const steps = at("[data-steps]");
          if (!steps) return;
          if (at("[data-back]")) {
            const to = steps.at.view === "value" ? "operator" : "field";
            this.show(steps, to);
            return this.focusIn(steps);
          }
          const pick = at("[data-pick]");
          if (pick) return this.pick(steps, pick.dataset.pick, pick.dataset.value);
          if (at("[data-apply]")) this.apply(steps);
        },

        pick(steps, what, value) {
          if (what === "choice") return this.done(steps, value);
          steps.at[what] = value;
          if (what === "field") {
            delete steps.at.operator;
            // One operator is no question.
            const only = [...this.field(steps).querySelectorAll("[data-pick=operator]")];
            if (only.length === 1) return this.pick(steps, "operator", only[0].dataset.value);
            this.show(steps, "operator");
          } else {
            if (this.kind(steps) === "none") return this.done(steps, null);
            this.show(steps, "value");
          }
          this.focusIn(steps);
        },

        field(steps) {
          return [...steps.querySelectorAll("[data-field-steps]")].find(
            (el) => el.dataset.fieldSteps === steps.at.field,
          );
        },

        operator(steps) {
          return this.field(steps)?.querySelector(
            `[data-pick=operator][data-value="${steps.at.operator}"]`,
          );
        },

        kind(steps) {
          return this.operator(steps)?.dataset.kind;
        },

        current(el, on) {
          if (on) el.setAttribute("aria-current", "true");
          else el.removeAttribute("aria-current");
        },

        // One view at a time; a view that is not shown is hidden from everyone.
        show(steps, view) {
          steps.at.view = view;
          const field = this.field(steps), kind = this.kind(steps);
          for (const el of steps.querySelectorAll("[data-view-of]"))
            el.hidden =
              el.dataset.viewOf !== view || (view !== "field" && !field?.contains(el));
          if (view === "operator")
            for (const el of field.querySelectorAll("[data-pick=operator]"))
              this.current(el, el.dataset.value === steps.at.operator);
          if (view !== "value") return;
          for (const el of field.querySelectorAll("[data-kinds]"))
            el.hidden = !el.dataset.kinds.split(" ").includes(kind);
          field.querySelector("[data-operator-name]").textContent =
            this.operator(steps).textContent.trim();
        },

        // The box opens: it starts at the first step, or at the value of its filter.
        toggled(e, before) {
          const steps = e.target.querySelector?.(":scope > [data-steps]");
          if (!steps || e.newState !== "open") return;
          // The popover gave the focus a moment ago; a key that was pressed since then counts.
          if (!before) return steps.at?.used || this.focusIn(steps);
          this.start(steps);
        },

        // Opened again while it was still closing: the browser tells no toggle then.
        again(root) {
          const steps = root.querySelector("[data-steps]");
          if (!steps?.closest("[popover]")?.matches(":popover-open")) return;
          this.start(steps);
          setTimeout(() => steps.at.used || this.focusIn(steps));
        },

        // Where the person is stays in a property of the element: LiveView takes the `data-*` that
        // it does not know off an ignored element.
        start(steps) {
          steps.at = {};
          for (const search of steps.querySelectorAll("[data-search]")) {
            search.value = "";
            this.search(search);
          }
          const filter = this.state.filters.find((f) => f.id === steps.dataset.filter);
          for (const input of steps.querySelectorAll("[data-one], [data-two], [data-many]")) {
            input.removeAttribute("aria-invalid");
            if (input.type === "checkbox") input.checked = false;
            else input.value = "";
          }
          if (!filter) return this.show(steps, "field");
          steps.at.field = filter.field;
          steps.at.operator = filter.operator;
          const field = this.field(steps), kind = this.kind(steps);
          const values = [filter.value ?? []].flat();
          if (kind === "one") {
            const input = field.querySelector("[data-one]");
            if (input) input.value = values[0];
          } else if (kind === "two") {
            field.querySelectorAll("[data-two]").forEach((el, i) => (el.value = values[i]));
          }
          for (const el of field.querySelectorAll("[data-many]"))
            el.checked = values.includes(el.value);
          for (const el of field.querySelectorAll("[data-pick=choice]"))
            this.current(el, kind === "one" && values.includes(el.dataset.value));
          this.show(steps, kind === "none" ? "operator" : "value");
        },

        // Into what the step is about, past the button back.
        focusIn(steps) {
          const all = [...steps.querySelectorAll("input, button")].filter((el) => el.checkVisibility());
          (
            all.find((el) => el.hasAttribute("aria-current")) ??
            all.find((el) => !el.matches("[data-back]"))
          )?.focus({ preventScroll: true });
        },

        apply(steps) {
          const field = this.field(steps), kind = this.kind(steps);
          if (kind === "many") {
            const chosen = [...field.querySelectorAll("[data-many]:checked")].map((el) => el.value);
            if (chosen.length) return this.done(steps, chosen);
            return field.querySelector("[data-many]")?.focus();
          }
          const inputs = [...field.querySelectorAll(kind === "two" ? "[data-two]" : "[data-one]")];
          // A number that is half written has no value either.
          const missing = inputs.filter((el) => el.value.trim() === "");
          for (const el of missing) el.setAttribute("aria-invalid", "true");
          if (missing.length) return missing[0].focus();
          const values = inputs.map((el) => el.value.trim());
          this.done(steps, kind === "two" ? values : values[0]);
        },

        done(steps, value) {
          const { field, operator } = steps.at, old = steps.dataset.filter;
          const id = old || "f" + Math.random().toString(36).slice(2, 9);
          const filter = { id, field, operator, value };
          const { filters } = this.state;
          const next = old ? filters.map((f) => (f.id === old ? filter : f)) : [...filters, filter];
          steps
            .closest("[data-moja-root]")
            .dispatchEvent(new CustomEvent("moja:close", { bubbles: true }));
          // Nothing new is nothing to tell.
          if (JSON.stringify(next) !== JSON.stringify(filters))
            this.send({ ...this.state, filters: next });
        },

        search(input) {
          const wanted = input.value.trim().toLocaleLowerCase();
          const list = input.closest("[data-list]");
          let found = 0;
          for (const el of list.querySelectorAll("[data-find]")) {
            el.hidden = !el.textContent.toLocaleLowerCase().includes(wanted);
            if (!el.hidden) found++;
          }
          list.querySelector("[data-none]").hidden = found > 0;
        },

        key(e) {
          const { target, key } = e;
          const chip = target.closest("[data-chip]"), steps = target.closest("[data-steps]");
          if (chip && !steps && (key === "Delete" || key === "Backspace")) {
            e.preventDefault();
            return this.remove(chip);
          }
          if (!steps) return;
          if (steps.at) steps.at.used = true;
          const typing = target.matches("input:not([type=checkbox])");
          if (key === "Enter" && target.matches("input")) {
            // Never the form around it.
            e.preventDefault();
            if (!target.matches("[data-search]")) return this.apply(steps);
            const first = [...target.closest("[data-list]").querySelectorAll("[data-find]")].find(
              (el) => !el.hidden,
            );
            return first?.matches("button") ? first.click() : first?.querySelector("input").focus();
          }
          const step = { ArrowDown: 1, ArrowUp: -1 }[key];
          if (!step || (typing && !target.matches("[data-search]"))) return;
          const all = [...steps.querySelectorAll("[data-search], [data-pick], [data-many]")].filter(
            (el) => el.checkVisibility(),
          );
          e.preventDefault();
          all[(all.indexOf(target) + step + all.length) % all.length]?.focus();
        },
      };
    </script>
    """
  end

  attr :id, :string, required: true
  attr :fields, :list, required: true
  attr :filter, :any, required: true

  # The three steps of one box. LiveView leaves them alone while they are open; a filter
  # or a list of fields that changed gives them a new id, and so new markup.
  defp steps(assigns) do
    known = for field <- assigns.fields, do: Map.delete(field, :format)
    words = dgettext("moja_ui", "Apply")

    assigns =
      assigns
      |> assign(:key, :erlang.phash2({known, assigns.filter, words}))
      |> assign(:choice, @choice)
      |> assign(:long?, length(assigns.fields) > @long)

    # The `:key` is needed beside the id. LiveView leaves out what did not change and lets the
    # browser take it from the old markup, which it does not find in an ignored element: buttons
    # and boxes would come out empty. An entry with a new key is always sent whole.
    ~H"""
    <div
      :for={key <- [@key]}
      :key={key}
      id={"#{@id}-steps-#{key}"}
      phx-update="ignore"
      data-steps
      data-filter={@filter && @filter["id"]}
      data-slot="filter-builder-steps"
    >
      <div :if={!@filter} data-view-of="field" data-list class="p-1">
        <.search_field :if={@long?} label={dgettext("moja_ui", "Search a field")} />
        <p class="px-2 py-1.5 text-xs text-muted-foreground">{dgettext("moja_ui", "Filter by")}</p>
        <ul class="max-h-64 overflow-y-auto">
          <li :for={field <- @fields}>
            <button type="button" data-find data-pick="field" data-value={field.id} class={@choice}>
              <.icon :if={field.icon} name={field.icon} class="text-muted-foreground" />{field.label}
            </button>
          </li>
        </ul>
        <.nothing />
      </div>
      <div :for={field <- @fields} data-field-steps={field.id}>
        <div data-view-of="operator" hidden>
          <.step_header back={!@filter}>{field.label}</.step_header>
          <ul class="max-h-72 overflow-y-auto p-1">
            <li :for={operator <- field.operators}>
              <button
                type="button"
                data-pick="operator"
                data-value={operator}
                data-kind={kind(operator)}
                class={["group/choice", @choice]}
              >
                {operator(operator)}
                <.current_mark />
              </button>
            </li>
          </ul>
        </div>
        <div data-view-of="value" hidden>
          <.step_header back={length(field.operators) > 1 or !@filter}>
            {field.label} <span data-operator-name class="font-normal text-muted-foreground"></span>
          </.step_header>
          <%= if field.options do %>
            <div data-kinds="one" data-list class="p-1">
              <.search_field
                :if={length(field.options) > 8}
                label={dgettext("moja_ui", "Search a value")}
              />
              <ul class="max-h-64 overflow-y-auto">
                <li :for={{label, value} <- field.options}>
                  <button
                    type="button"
                    data-find
                    data-pick="choice"
                    data-value={value}
                    class={["group/choice", @choice]}
                  >
                    {label}
                    <.current_mark />
                  </button>
                </li>
              </ul>
              <.nothing />
            </div>
            <div data-kinds="many" data-list class="p-1">
              <.search_field
                :if={length(field.options) > 8}
                label={dgettext("moja_ui", "Search a value")}
              />
              <div class="max-h-64 overflow-y-auto">
                <label
                  :for={{{label, value}, index} <- Enum.with_index(field.options)}
                  data-find
                  class={[@choice, "has-focus-visible:bg-accent"]}
                >
                  <.checkbox
                    id={"#{@id}-#{field.id}-#{index}"}
                    value={value}
                    checked={false}
                    hidden_input={false}
                    data-many
                  />
                  {label}
                </label>
              </div>
              <.nothing />
              <.apply_button class="m-1 mt-2" />
            </div>
          <% else %>
            <div data-kinds="one" class="grid gap-3 p-3">
              <.value_input field={field} name={dgettext("moja_ui", "Value")} data-one />
              <.apply_button />
            </div>
            <div data-kinds="two" class="grid gap-3 p-3">
              <div class="grid grid-cols-[auto_1fr] items-center gap-2 text-sm">
                <span aria-hidden="true" class="text-muted-foreground">{dgettext("moja_ui", "From")}</span>
                <.value_input field={field} name={dgettext("moja_ui", "From")} data-two />
                <span aria-hidden="true" class="text-muted-foreground">{dgettext("moja_ui", "To")}</span>
                <.value_input field={field} name={dgettext("moja_ui", "To")} data-two />
              </div>
              <.apply_button />
            </div>
          <% end %>
        </div>
      </div>
    </div>
    """
  end

  attr :back, :boolean, required: true
  slot :inner_block, required: true

  defp step_header(assigns) do
    ~H"""
    <div class="flex min-h-10 items-center gap-1 border-b px-1 text-sm font-medium">
      <.button
        :if={@back}
        variant="ghost"
        size="icon-sm"
        label={dgettext("moja_ui", "Back")}
        data-back
      >
        <.icon name="chevron-left" class="rtl:-scale-x-100" />
      </.button>
      <p class={!@back && "ps-2"}>{render_slot(@inner_block)}</p>
    </div>
    """
  end

  attr :field, :map, required: true
  attr :name, :string, required: true
  attr :rest, :global

  defp value_input(assigns) do
    ~H"""
    <div class="flex items-center gap-2">
      <.input
        type={@field.type}
        size="sm"
        step={@field.type == "number" && "any"}
        aria-label={"#{@field.label}: #{@name}"}
        autocomplete="off"
        {@rest}
      />
      <span :if={@field.unit} class="shrink-0 text-sm text-muted-foreground">{@field.unit}</span>
    </div>
    """
  end

  attr :label, :string, required: true

  defp search_field(assigns) do
    ~H"""
    <.input
      type="text"
      size="sm"
      data-search
      placeholder={dgettext("moja_ui", "Search…")}
      aria-label={@label}
      autocomplete="off"
      class="mb-1"
    />
    """
  end

  defp nothing(assigns) do
    ~H"""
    <p data-none hidden class="px-2 py-1.5 text-sm text-muted-foreground">
      {dgettext("moja_ui", "No results")}
    </p>
    """
  end

  defp current_mark(assigns) do
    ~H"""
    <.icon name="check" class="ms-auto hidden group-aria-[current]/choice:block" />
    """
  end

  attr :class, :any, default: nil

  defp apply_button(assigns) do
    ~H"""
    <.button size="sm" data-apply class={@class}>{dgettext("moja_ui", "Apply")}</.button>
    """
  end

  @doc """
  The filters of an event, a URL or a database that fit `fields`, as `value` takes them.

  Everything else is dropped: a field, an operator or an option that is not offered, a text that is no
  number or no date, an empty value. Fifty filters at most.
  """
  @spec cast(map() | nil, [map()]) :: %{required(String.t()) => String.t() | [map()]}
  def cast(params, fields) do
    params = params || %{}
    fields = Map.new(fields, fn field -> field |> field!() |> then(&{&1.id, &1}) end)
    list = if is_list(params["filters"]), do: params["filters"], else: []

    filters =
      list
      |> Enum.take(@most)
      |> Enum.with_index(1)
      |> Enum.flat_map(fn {filter, index} -> cast_filter(filter, index, fields) end)
      |> Enum.uniq_by(& &1["id"])

    %{"match" => if(params["match"] == "any", do: "any", else: "all"), "filters" => filters}
  end

  defp cast_filter(%{"field" => id, "operator" => operator} = filter, index, fields)
       when is_binary(id) do
    with %{} = field <- fields[id],
         true <- operator in field.operators,
         {:ok, value} <- cast_value(kind(operator), filter["value"], field) do
      [
        %{
          "id" => id(filter["id"], index),
          "field" => id,
          "operator" => operator,
          "value" => value
        }
      ]
    else
      _ -> []
    end
  end

  defp cast_filter(_filter, _index, _fields), do: []

  # It becomes a part of a DOM id.
  defp id(id, index) when is_binary(id),
    do: if(id =~ ~r/\A[A-Za-z0-9_-]{1,40}\z/, do: id, else: id(nil, index))

  defp id(_id, index), do: "f#{index}"

  defp cast_value("none", _value, _field), do: {:ok, nil}

  defp cast_value("one", value, field), do: cast_one(value, field)

  defp cast_value("two", [low, high], field) do
    with {:ok, low} <- cast_one(low, field), {:ok, high} <- cast_one(high, field) do
      if order(low, field.type) <= order(high, field.type),
        do: {:ok, [low, high]},
        else: {:ok, [high, low]}
    end
  end

  defp cast_value("many", values, field) when is_list(values) do
    case for value <- values, {:ok, value} <- [cast_one(value, field)], do: value do
      [] -> :error
      kept -> {:ok, Enum.uniq(kept)}
    end
  end

  defp cast_value(_kind, _value, _field), do: :error

  defp cast_one(value, field) when is_binary(value) and byte_size(value) <= 500 do
    value = String.trim(value)

    ok? =
      cond do
        value == "" -> false
        field.options -> Enum.any?(field.options, fn {_label, known} -> known == value end)
        field.type == "number" -> match?({_number, ""}, Float.parse(value))
        field.type == "date" -> match?({:ok, _date}, Date.from_iso8601(value))
        true -> String.valid?(value)
      end

    if ok?, do: {:ok, value}, else: :error
  end

  defp cast_one(_value, _field), do: :error

  # An ISO date sorts as text.
  defp order(value, "number"), do: value |> Float.parse() |> elem(0)
  defp order(value, _type), do: value

  defp field!(%{id: id, label: label, type: type} = field) do
    type = to_string(type)

    if type not in @types do
      raise ArgumentError,
            "filter_builder: field #{inspect(id)} has the type #{inspect(type)}, " <>
              "which is none of #{Enum.join(@types, ", ")}"
    end

    all = Map.fetch!(@operators, type)
    operators = if field[:operators], do: Enum.map(field.operators, &to_string/1), else: all

    for operator <- operators, operator not in all do
      raise ArgumentError,
            "filter_builder: #{inspect(operator)} is no operator for #{type} (field #{inspect(id)}); " <>
              "use some of #{Enum.join(all, ", ")}"
    end

    %{
      id: to_string(id),
      label: label,
      type: type,
      operators: operators,
      options: options(type, field[:options]),
      icon: field[:icon],
      unit: field[:unit],
      format: field[:format]
    }
  end

  defp options("boolean", nil),
    do: [{dgettext("moja_ui", "Yes"), "true"}, {dgettext("moja_ui", "No"), "false"}]

  defp options(type, options) when type in ~w(select boolean) do
    for option <- options || [] do
      case option do
        {label, value} -> {to_string(label), to_string(value)}
        value -> {to_string(value), to_string(value)}
      end
    end
  end

  defp options(_type, _options), do: nil

  # The value on the chip.
  defp shown(_field, %{"value" => nil}), do: nil

  defp shown(_field, %{"value" => [_, _, _ | _] = values, "operator" => operator})
       when operator in ~w(any_of none_of),
       do: dgettext("moja_ui", "%{count} chosen", count: length(values))

  defp shown(field, %{"value" => [low, high], "operator" => "between"}),
    do:
      dgettext("moja_ui", "%{low} and %{high}",
        low: written(field, low),
        high: written(field, high)
      )

  defp shown(field, %{"value" => values}) when is_list(values),
    do: Enum.map_join(values, ", ", &written(field, &1))

  defp shown(field, %{"value" => value}), do: written(field, value)

  defp written(%{options: options}, value) when is_list(options),
    do: Enum.find_value(options, value, fn {label, known} -> known == value && label end)

  defp written(field, value) do
    text = if field.format, do: field.format.(value), else: value
    if field.unit, do: "#{text} #{field.unit}", else: text
  end

  defp kind(operator), do: Map.get(@kinds, operator, "one")

  defp operator("contains"), do: dgettext("moja_ui", "contains")
  defp operator("not_contains"), do: dgettext("moja_ui", "does not contain")
  defp operator("is"), do: dgettext("moja_ui", "is")
  defp operator("is_not"), do: dgettext("moja_ui", "is not")
  defp operator("starts_with"), do: dgettext("moja_ui", "starts with")
  defp operator("more"), do: dgettext("moja_ui", "is more than")
  defp operator("less"), do: dgettext("moja_ui", "is less than")
  defp operator("before"), do: dgettext("moja_ui", "is before")
  defp operator("after"), do: dgettext("moja_ui", "is after")
  defp operator("between"), do: dgettext("moja_ui", "is between")
  defp operator("any_of"), do: dgettext("moja_ui", "is any of")
  defp operator("none_of"), do: dgettext("moja_ui", "is none of")
  defp operator("empty"), do: dgettext("moja_ui", "is empty")
  defp operator("not_empty"), do: dgettext("moja_ui", "is not empty")

  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil), do: JS.push(event)
  defp to_js(event, target), do: JS.push(event, target: target)
end
