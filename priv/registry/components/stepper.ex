defmodule MojaUI.Components.Stepper do
  @moduledoc """
  The numbered steps of a longer task, showing what is done and where the person is.

  Markup only, no JavaScript. One `:step` per step, in order:

      <.stepper value={@step} label="Set-up">
        <:step label="Account" patch="?step=1" />
        <:step label="Address" patch="?step=2" />
        <:step label="Notes" optional patch="?step=3" />
      </.stepper>

  `value` is the current step: its number, counted from 1, or its `value`.
  The steps before it are done and the steps after it are still to do. A
  `value` past the last step means all of them are done. A step can also say
  `done` itself, when the order is free, and `error`, when it needs attention.

  A step with `navigate`, `patch` or `href` is a link; without one it is plain
  text. A horizontal stepper on a narrow screen (below 640 px) becomes
  "2 of 5" with the current step's name and a thin track; a vertical one stays
  as it is.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` moves between the steps that are links and `Enter`
  follows one.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "stepper"

  attr :id, :string, default: nil

  attr :label, :string,
    default: nil,
    doc: "The name of the list of steps. Defaults to the translated word for \"Steps\"."

  attr :value, :any,
    default: 1,
    doc: "The current step: its number from 1, or the `value` of its `:step`."

  attr :orientation, :string,
    default: "horizontal",
    values: ~w(horizontal vertical),
    doc: "`horizontal` puts the steps across, `vertical` down."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :step, required: true, doc: "One step." do
    attr :label, :string, required: true, doc: "The step's name."
    attr :value, :any, doc: "What the stepper's `value` may name. Defaults to the number."
    attr :description, :string, doc: "A short line under the name."
    attr :optional, :boolean, doc: "Marks the step as one that can be left out."
    attr :error, :boolean, doc: "The step needs attention."
    attr :done, :boolean, doc: "Says done or not, whatever the step's place."
    attr :navigate, :string, doc: "As on `Phoenix.Component.link/1`."
    attr :patch, :string, doc: "As on `Phoenix.Component.link/1`."
    attr :href, :string, doc: "As on `Phoenix.Component.link/1`."
  end

  def stepper(assigns) do
    unless assigns.orientation in ~w(horizontal vertical) do
      raise ArgumentError, "stepper: unknown orientation #{inspect(assigns.orientation)}"
    end

    steps = steps(assigns.step, assigns.value)

    assigns =
      assigns
      |> assign(:steps, steps)
      |> assign(:count, length(steps))
      |> assign(:now, Enum.find(steps, & &1.current))
      |> assign(:errors, Enum.filter(steps, & &1.error))
      |> assign(:links, Enum.any?(steps, &(&1.link != [])))
      |> assign(:across, assigns.orientation == "horizontal")

    ~H"""
    <.dynamic_tag
      tag_name={if @links, do: "nav", else: "div"}
      id={@id}
      data-slot="stepper"
      data-orientation={@orientation}
      role={if @links, do: nil, else: "group"}
      aria-label={@label || dgettext("moja_ui", "Steps")}
      class={cn(["w-full", @class])}
      {@rest}
    >
      <ol class={cn(["flex", if(@across, do: "w-full items-start max-sm:hidden", else: "flex-col")])}>
        <li
          :for={step <- @steps}
          data-slot="stepper-step"
          data-state={step.state}
          aria-current={step.current && "step"}
          class={
            cn([
              "group/step relative",
              if(@across,
                do: "flex flex-1 items-start gap-2 last:flex-none",
                else: "pb-6 last:pb-0"
              )
            ])
          }
        >
          <.step_body step={step} />
          <span
            aria-hidden="true"
            data-slot="stepper-line"
            class={
              cn([
                "group-last/step:hidden",
                if(@across,
                  do: "me-2 mt-4 h-px min-w-4 flex-1",
                  else: "absolute start-4 top-9 bottom-1 w-px"
                ),
                "bg-border"
              ])
            }
          >
            <span class={[
              "block bg-primary transition-[width,height] duration-(--motion-slow) ease-enter",
              if(@across, do: "h-full", else: "w-full"),
              case {@across, step.done} do
                {true, true} -> "w-full"
                {true, false} -> "w-0"
                {false, true} -> "h-full"
                {false, false} -> "h-0"
              end
            ]}></span>
          </span>
        </li>
      </ol>
      <div :if={@across} data-slot="stepper-compact" class="grid gap-2 sm:hidden">
        <p class="text-sm" aria-current={@now && "step"}>
          <span class="text-muted-foreground tabular-nums">
            {dgettext("moja_ui", "%{current} of %{total}",
              current: if(@now, do: @now.number, else: @count),
              total: @count
            )}
          </span>
          <span class="ms-2 font-medium">
            {if @now, do: @now.label, else: dgettext("moja_ui", "All done")}
          </span>
          <span :if={@now && @now.optional} class="ms-1 text-xs text-muted-foreground">
            {dgettext("moja_ui", "Optional")}
          </span>
        </p>
        <div aria-hidden="true" class="flex gap-1">
          <span
            :for={step <- @steps}
            class={
              cn([
                "h-1 flex-1 rounded-full transition-colors duration-(--motion-slow) ease-enter",
                cond do
                  step.error -> "bg-destructive"
                  step.done or step.current -> "bg-primary"
                  true -> "bg-muted"
                end
              ])
            }
          />
        </div>
        <ul :if={@errors != []} class="grid text-sm text-destructive">
          <li :for={step <- @errors}>
            <.link
              :if={step.link != []}
              {step.link}
              class="inline-flex min-h-10 items-center underline underline-offset-4"
            >
              {dgettext("moja_ui", "Needs attention: %{step}", step: step.label)}
            </.link>
            <span :if={step.link == []}>
              {dgettext("moja_ui", "Needs attention: %{step}", step: step.label)}
            </span>
          </li>
        </ul>
      </div>
    </.dynamic_tag>
    """
  end

  attr :step, :map, required: true

  defp step_body(%{step: %{link: []}} = assigns) do
    ~H"""
    <span class="flex items-start gap-2">
      <.step_marker step={@step} />
      <.step_text step={@step} />
    </span>
    """
  end

  defp step_body(assigns) do
    ~H"""
    <.link {@step.link} class="group/link flex min-h-10 items-start gap-2 rounded-md">
      <.step_marker step={@step} />
      <.step_text step={@step} />
    </.link>
    """
  end

  defp step_marker(assigns) do
    ~H"""
    <span
      aria-hidden="true"
      data-slot="stepper-marker"
      class={
        cn([
          "relative flex size-8 shrink-0 items-center justify-center rounded-full border text-sm font-medium tabular-nums transition-colors duration-(--motion-slow) ease-enter",
          cond do
            @step.error -> "border-destructive text-destructive"
            @step.done -> "border-primary bg-primary text-primary-foreground"
            @step.current -> "border-2 border-primary text-foreground"
            true -> "border-muted-foreground text-muted-foreground"
          end
        ])
      }
    >
      <.icon :if={@step.error} name="triangle-alert" />
      <.icon :if={!@step.error && @step.done} name="check" />
      <span :if={!@step.error && !@step.done}>{@step.number}</span>
    </span>
    """
  end

  defp step_text(assigns) do
    ~H"""
    <span class="grid pt-1.5 text-start text-sm leading-5">
      <span class={
        cn([
          "font-medium group-hover/link:underline group-hover/link:underline-offset-4",
          @step.error && "text-destructive",
          !@step.error && !@step.current && !@step.done && "text-muted-foreground"
        ])
      }>
        <span :if={@step.error} class="sr-only">{dgettext("moja_ui", "Error:")}</span>
        <span :if={!@step.error && @step.done} class="sr-only">{dgettext("moja_ui", "Done:")}</span>
        {@step.label}
      </span>
      <span :if={@step.description} class="text-xs text-muted-foreground">{@step.description}</span>
      <span :if={@step.optional} class="text-xs text-muted-foreground">
        {dgettext("moja_ui", "Optional")}
      </span>
    </span>
    """
  end

  defp steps(slots, value) do
    numbered = Enum.with_index(slots, 1)
    now = current(numbered, value)

    for {slot, number} <- numbered do
      done =
        case slot[:done] do
          nil -> number < now
          done -> done
        end

      %{
        number: number,
        label: slot.label,
        description: slot[:description],
        optional: slot[:optional] == true,
        error: slot[:error] == true,
        current: number == now,
        done: done && number != now,
        state:
          cond do
            slot[:error] -> "error"
            number == now -> "current"
            done -> "done"
            true -> "todo"
          end,
        link: for(key <- [:navigate, :patch, :href], to = slot[key], do: {key, to})
      }
    end
  end

  defp current(_numbered, nil), do: 1
  defp current(_numbered, number) when is_integer(number), do: number

  defp current(numbered, value) do
    value = to_string(value)

    case Enum.find(numbered, fn {slot, n} -> to_string(slot[:value] || n) == value end) do
      {_slot, number} ->
        number

      nil ->
        case Integer.parse(value) do
          {number, ""} -> number
          _ -> 1
        end
    end
  end
end
