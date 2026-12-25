defmodule MojaUI.Components.Trace do
  @moduledoc """
  A list of steps with their status and duration, such as what an assistant did.

  Markup only, no JavaScript. A step with content is a `collapsible`, a native
  `<details>`, so the browser opens and closes it.

      <.trace label="What the assistant did">
        <.trace_step id="search" title="Searched the notes" status="done" duration="1.2 s">
          <.trace>
            <.trace_step title="Read plan.md" status="done" duration="0.3 s" />
            <.trace_step title="Read old.md" status="error" duration="0.1 s" />
          </.trace>
        </.trace_step>
        <.trace_step title="Writing the answer" status="running" />
      </.trace>

  A step's content is anything: text, code, or another `trace` for the steps
  inside it. A step without content is a plain line.

  A step with content needs an `id`, so that it stays open, or closed, as the
  person left it while the server adds steps and changes their status. `open` is
  only the state it starts in.

  `duration` is text you have formatted, in the reader's language. The status has
  an icon and the same word for a screen reader; `icon` draws another one, for the
  kind of step, and the word stays. A calm shine passes over the title of a step
  that runs, and stands still under reduced motion. A change of status is not
  announced: when the reader waits for the result, say it in a `role="status"`
  of your own.

  ## Keyboard

  Pattern: Disclosure (Show/Hide)

  | Key | Action |
  |---|---|
  | `Enter`, `Space` | Opens or closes the focused step |
  | `Tab`, `Shift+Tab` | Moves to the next or the previous step that opens |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Collapsible
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "trace"

  # The shadcn/ui `trace` registry item. Its 60% and 70% opacities are left out,
  # because text that faint fails the contrast WCAG asks for.
  @line "flex w-fit max-w-full min-w-0 items-center gap-2 text-sm text-muted-foreground"

  # The shine of `marker_content`'s `shimmer`, over the title of a running step. In
  # an app whose `moja_ui.css` has no `moja-shimmer` the text stands still.
  @shine "animate-shimmer bg-[linear-gradient(100deg,var(--muted-foreground)_42%,var(--foreground)_50%,var(--muted-foreground)_58%)] " <>
           "bg-[length:250%_100%] bg-clip-text text-transparent " <>
           "rtl:[animation-direction:reverse] motion-reduce:animate-none " <>
           "motion-reduce:bg-none motion-reduce:text-muted-foreground"

  @icons %{
    "pending" => {"circle", nil},
    "running" => {"loader-circle", "animate-spin motion-reduce:animate-none"},
    "done" => {"circle-check", nil},
    "error" => {"circle-alert", "text-destructive"},
    "skipped" => {"circle-dashed", nil}
  }

  attr :label, :string,
    default: nil,
    doc:
      "The accessible name of the list. Give the outer one a name; an inner one has its step's."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The `trace_step`s."

  @doc "The list of steps."
  def trace(assigns) do
    ~H"""
    <ol
      role="list"
      aria-label={@label}
      data-slot="trace"
      class={cn(["flex w-full min-w-0 list-none flex-col gap-2", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ol>
    """
  end

  attr :id, :string, default: nil, doc: "Required when the step has content."
  attr :title, :string, required: true, doc: "What the step does or did."

  attr :status, :string,
    default: "done",
    values: ~w(pending running done error skipped),
    doc: "Shown as an icon and spoken as a word. `skipped` is for a step left out or not allowed."

  attr :icon, :string,
    default: nil,
    doc:
      "An icon for the kind of step, such as `terminal`, in place of the one for its status. " <>
        "While the step runs, the turning icon stays."

  attr :duration, :string, default: nil, doc: "How long it took, as text: `1.2 s`."

  attr :open, :boolean,
    default: false,
    doc: "Whether the content starts open. The browser owns it after that."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "What the step shows when it is opened."

  @doc "One step. With content, it opens and closes."
  def trace_step(assigns) do
    if assigns.inner_block != [] and assigns.id in [nil, ""] do
      raise ArgumentError,
            "<.trace_step title=#{inspect(assigns.title)}> has content, so it needs an `id`"
    end

    ~H"""
    <li id={@id} data-slot="trace-step" data-status={@status} class={cn(["min-w-0", @class])} {@rest}>
      <div :if={@inner_block == []} class={line()}>
        <.line title={@title} status={@status} icon={@icon} duration={@duration} />
      </div>
      <.collapsible
        :if={@inner_block != []}
        id={"#{@id}-details"}
        open={@open}
      >
        <.collapsible_trigger class={[line(), "rounded-md transition-colors hover:text-foreground"]}>
          <.line title={@title} status={@status} icon={@icon} duration={@duration} />
          <.icon
            name="chevron-right"
            class="-ms-1 transition-transform in-[[open]>summary]:rotate-90 motion-reduce:transition-none rtl:-scale-x-100"
          />
        </.collapsible_trigger>
        <.collapsible_content class="ms-2 mt-2 mb-1 min-w-0 border-s ps-4 pe-1 text-sm leading-relaxed wrap-break-word text-muted-foreground">
          {render_slot(@inner_block)}
        </.collapsible_content>
      </.collapsible>
    </li>
    """
  end

  defp line, do: @line

  attr :title, :string, required: true
  attr :status, :string, required: true
  attr :icon, :string, required: true
  attr :duration, :string, required: true

  defp line(assigns) do
    {icon, icon_class} =
      Map.get(@icons, assigns.status) ||
        raise ArgumentError,
              "invalid value #{inspect(assigns.status)} for attribute status. " <>
                "Allowed values: \"pending\", \"running\", \"done\", \"error\", \"skipped\""

    icon = if assigns.status == "running", do: icon, else: assigns.icon || icon
    assigns = assign(assigns, icon: icon, icon_class: icon_class, shine: @shine)

    ~H"""
    <.icon name={@icon} class={@icon_class} />
    <span
      data-slot="trace-title"
      class={
        cn([
          "min-w-0 truncate",
          @status == "error" && "text-destructive",
          @status == "running" && @shine
        ])
      }
    >
      {@title}
    </span>
    <span class="sr-only">{status_text(@status)}</span>
    <span :if={@duration} data-slot="trace-duration" class="shrink-0 tabular-nums">
      {@duration}
    </span>
    """
  end

  defp status_text("pending"), do: dgettext("moja_ui", "Waiting")
  defp status_text("running"), do: dgettext("moja_ui", "Running")
  defp status_text("done"), do: dgettext("moja_ui", "Done")
  defp status_text("error"), do: dgettext("moja_ui", "Failed")
  defp status_text("skipped"), do: dgettext("moja_ui", "Skipped")
end
