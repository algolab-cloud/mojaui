defmodule MojaUI.Components.Rating do
  @moduledoc """
  A row of stars for giving a rating, or for showing one.

  Markup plus a colocated hook (`.Rating`), no UI SDK. The stars are native
  radio buttons, so the browser does the keyboard, the form and the
  right-to-left order; the hook only keeps the chosen star across patches.

      <.field :let={c} field={@form[:score]} label="Your rating">
        <.rating {c} clearable aria-labelledby={"\#{c.id}-label"} />
      </.field>

      <.rating value={4.5} readonly label="Average" />

  ## Giving a rating

  The stars run from 1 to `max` (default `5`), and the chosen star and the ones
  before it are filled. With `clearable`, a button with a cross follows the
  stars once one is chosen; it sets the value back to empty. A form always
  receives the name, with `""` when nothing is chosen.

  The chosen star stays after a server patch, also in a form that is sent on
  submit only. It is replaced when the server's value has changed since the
  last patch, and that sends no event.

  ## Showing a rating

  With `readonly` it is a picture with a name, such as "Average: 4.5 out of 5".
  The value is rounded to the nearest half star. With a `name`, the value is
  still sent with the form.

  A group that gives a rating needs a name: `label`, or `aria-labelledby`.

  ## Keyboard

  Pattern: Radio Group

  | Key | Action |
  |---|---|
  | `Tab`, `Shift+Tab` | Moves focus to the chosen star (or the first), and out |
  | `ArrowRight`, `ArrowDown` | Moves to the next star and chooses it |
  | `ArrowLeft`, `ArrowUp` | Moves to the previous star and chooses it |
  | `Space` | Chooses the focused star when none is chosen |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "rating"

  @filled "[&_svg]:fill-current [&_svg]:text-primary"

  @choice "relative inline-flex cursor-pointer items-center justify-center rounded-sm " <>
            "text-muted-foreground has-[input:focus-visible]:outline-2 " <>
            "has-[input:focus-visible]:outline-solid has-[input:focus-visible]:outline-ring " <>
            "[&_svg]:transition-[scale,fill,color] [&_svg]:duration-(--motion-fast) [&_svg]:ease-enter " <>
            "active:not-has-[input:disabled]:[&_svg]:scale-75 " <>
            "has-[input:disabled]:cursor-not-allowed pointer-coarse:h-10"

  # A star is filled when it, or a star after it, is the chosen one.
  @star "has-[input:checked]:[&_svg]:fill-current has-[input:checked]:[&_svg]:text-primary " <>
          "has-[~label>input[data-star]:checked]:[&_svg]:fill-current " <>
          "has-[~label>input[data-star]:checked]:[&_svg]:text-primary"

  attr :id, :string,
    default: nil,
    doc: "Required to give a rating, unless `field` is given. Star ids derive from it."

  attr :name, :string, doc: "The name the number is sent under. With `field`, it comes from it."

  attr :value, :any,
    doc: "The rating: a number, a `Decimal` or text, or `nil`. With `field`, from it."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:score]`. Gives id, name, value and `aria-invalid`."

  attr :max, :integer, default: 5, doc: "The number of stars."
  attr :readonly, :boolean, default: false, doc: "Shows the rating, in half stars."
  attr :clearable, :boolean, default: false, doc: "Adds the button that takes the rating back."
  attr :disabled, :boolean, default: false

  attr :size, :string,
    default: "default",
    values: ~w(default sm),
    doc: "The stars' size: `default` is 20 px, `sm` is 16 px."

  attr :icon, :string,
    default: "star",
    doc: "The shape: `star`, or another icon of one closed outline, such as `heart`."

  attr :label, :string,
    default: nil,
    doc: "The accessible name. When giving a rating it may be `aria-labelledby` instead."

  attr :class, :any, default: nil, doc: "Merged after the base classes, on the root."
  attr :rest, :global, doc: "Spread on the root: `aria-*`, `phx-*`."

  def rating(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> rating()
  end

  def rating(%{readonly: true} = assigns) do
    max = assigns.max
    shown = half(assigns[:value], max)

    text =
      if shown,
        do: dgettext("moja_ui", "%{value} out of %{max}", value: format(shown), max: max),
        else: dgettext("moja_ui", "No rating")

    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:value, fn -> nil end)
      |> assign(:level, shown || 0)
      |> assign(:text, if(assigns.label, do: "#{assigns.label}: #{text}", else: text))
      |> assign(:star_size, star_size(assigns.size))

    ~H"""
    <div
      id={@id}
      role="img"
      aria-label={@text}
      data-slot="rating"
      data-readonly
      class={cn(["inline-flex items-center gap-0.5", @disabled && "opacity-50", @class])}
      {@rest}
    >
      <input
        :if={@name}
        type="hidden"
        name={@name}
        value={to_string(@value)}
        disabled={@disabled}
      />
      <span
        :for={star <- 1..@max}
        data-fill={fill(star, @level)}
        class={
          cn(["relative inline-flex text-muted-foreground", fill(star, @level) == "full" && filled()])
        }
      >
        <.icon name={@icon} class={@star_size} />
        <span
          :if={fill(star, @level) == "half"}
          class="absolute inset-y-0 start-0 w-1/2 overflow-hidden"
        >
          <.icon name={@icon} class={[@star_size, "fill-current text-primary"]} />
        </span>
      </span>
    </div>
    """
  end

  def rating(assigns) do
    id =
      assigns.id ||
        raise ArgumentError, "<.rating> needs either `field` or `id`, so its stars can have ids"

    unless assigns.label || assigns.rest[:"aria-labelledby"] || assigns.rest[:"aria-label"] do
      raise ArgumentError,
            "<.rating> needs a `label` or an `aria-labelledby`, its accessible name"
    end

    assigns = assign_new(assigns, :name, fn -> nil end)

    assigns =
      assigns
      |> assign(:id, id)
      |> assign(:group, assigns.name || id)
      |> assign(:chosen, chosen(assigns[:value]))
      |> assign(:choice_class, choice_class(assigns.size, assigns.max))
      |> assign(:star_class, @star)
      |> assign(:star_size, star_size(assigns.size))

    ~H"""
    <div
      id={@id}
      phx-hook=".Rating"
      role="radiogroup"
      aria-label={@label}
      aria-disabled={@disabled && "true"}
      data-slot="rating"
      data-moja-value={@chosen}
      class={cn(["group/rating inline-flex w-fit items-center", @disabled && "opacity-50", @class])}
      {@rest}
    >
      <input :if={@name} type="hidden" name={@name} value="" disabled={@disabled} />
      <label :for={star <- 1..@max} class={cn([@choice_class, @star_class])}>
        <input
          type="radio"
          id={"#{@id}-#{star}"}
          name={@group}
          value={star}
          checked={@chosen == star}
          disabled={@disabled}
          aria-label={dngettext("moja_ui", "%{count} star", "%{count} stars", star, count: star)}
          data-star
          class="sr-only"
        />
        <.icon name={@icon} class={@star_size} />
      </label>
      <label
        :if={@clearable and not @disabled}
        class={
          cn([
            @choice_class,
            "invisible ms-1 hover:text-foreground has-[input:focus-visible]:visible " <>
              "group-has-[input[data-star]:checked]/rating:visible"
          ])
        }
      >
        <input
          type="radio"
          id={"#{@id}-clear"}
          name={@group}
          value=""
          aria-label={dgettext("moja_ui", "No rating")}
          class="sr-only"
        />
        <.icon name="x" />
      </label>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Rating">
      // A patch sets every radio back to the server's rendering, so a star the
      // server has not been told of would be lost.
      export default {
        mounted() {
          this.server = this.el.dataset.mojaValue;
          this.mark();
        },

        beforeUpdate() {
          this.kept = this.el.querySelector("input:checked")?.value;
        },

        updated() {
          this.mark();
          const server = this.el.dataset.mojaValue;
          if (server !== this.server) {
            this.server = server;
            return;
          }
          for (const input of this.el.querySelectorAll("input[type=radio]")) {
            const checked = input.value === this.kept;
            if (input.checked !== checked) input.checked = checked;
          }
        },

        // LiveView calls the hook only for an element that differs from the server's
        // rendering, and a chosen radio does not: the choice is no attribute.
        mark() {
          this.el.dataset.live = "";
        },
      };
    </script>
    """
  end

  defp filled, do: @filled

  # A long row is narrower, so ten stars still fit a phone.
  defp choice_class(size, max) do
    cn([
      @choice,
      if(size == "sm", do: "h-8 w-6", else: "h-9 w-7"),
      if(max > 5, do: "pointer-coarse:w-7", else: "pointer-coarse:w-9")
    ])
  end

  defp star_size("sm"), do: "size-4"
  defp star_size("default"), do: "size-5"

  defp fill(star, level) when level >= star, do: "full"
  defp fill(star, level) when level >= star - 0.5, do: "half"
  defp fill(_star, _level), do: "empty"

  defp number(nil), do: nil
  defp number(value) when is_number(value), do: value

  defp number(value) do
    case value |> to_string() |> Float.parse() do
      {float, _rest} -> float
      :error -> nil
    end
  end

  defp chosen(value) do
    case number(value) do
      nil -> nil
      n -> round(n)
    end
  end

  # The nearest half star, held to the row.
  defp half(value, max) do
    case number(value) do
      nil -> nil
      n -> (round(n * 2) / 2) |> max(0) |> min(max)
    end
  end

  defp format(n) do
    if n == trunc(n), do: Integer.to_string(trunc(n)), else: Float.to_string(n / 1)
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")
end
