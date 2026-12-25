defmodule MojaUI.Components.AppWelcome do
  @moduledoc """
  The first page of a new account: a few steps, how far the person is, and where to find help.

  A block. The host says which steps are done. The first one that is not
  is the step to take now: it stands out, with what it is for and its button.

      <.app_welcome id="welcome" title="Welcome, Asha" steps={@steps} on_skip="skip">
        <:help>…links…</:help>
        <:ready><.button navigate="/">Open the app</.button></:ready>
      </.app_welcome>

  A step is `%{id: …, title: …, action: "Add a product"}` with `navigate`, `patch`
  or `href`, and optionally `description`, `icon`, `done` and `note`, such as
  "2 minutes". Without a link, `on_step` sends its `id`.

  When every step is done the block says so and shows `:ready`.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` moves through the steps' buttons and the links.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Progress, only: [progress: 1]
  import MojaUI.Components.Skeleton, only: [skeleton: 1]

  @moja_ui_name "app_welcome"

  attr :id, :string, required: true, doc: "Part ids are derived from it."
  attr :title, :string, required: true, doc: "The page's heading."
  attr :description, :string, default: nil, doc: "A line under the title."
  attr :steps, :list, required: true, doc: "The steps, in order."
  attr :on_step, :any, default: nil, doc: "Sends the `id` of a step that has no link."
  attr :on_skip, :any, default: nil, doc: "Shows \"Do this later\" and sends this event."
  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :ready_title, :string, default: nil, doc: "Defaults to \"Everything is ready\"."
  attr :loading, :boolean, default: false, doc: "Placeholders in place of the steps."
  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :logo, doc: "A mark above the title."
  slot :help, doc: "Under the steps: where to find help."
  slot :ready, doc: "What to do next, once every step is done."

  def app_welcome(assigns) do
    done = Enum.count(assigns.steps, & &1[:done])
    now = Enum.find(assigns.steps, &(!&1[:done]))

    assigns =
      assign(assigns,
        done: done,
        count: length(assigns.steps),
        now: now && now.id,
        summary:
          dgettext("moja_ui", "%{done} of %{count} done",
            done: done,
            count: length(assigns.steps)
          )
      )

    ~H"""
    <div
      id={@id}
      data-slot="app-welcome"
      aria-busy={@loading && "true"}
      class={cn(["mx-auto flex w-full max-w-2xl flex-col gap-8 p-4 py-10 md:p-6 md:py-16", @class])}
      {@rest}
    >
      <div class="grid gap-2">
        <div :if={@logo != []} class="mb-2 flex">{render_slot(@logo)}</div>
        <h1 class="text-2xl font-semibold tracking-tight text-balance">{@title}</h1>
        <p :if={@description} class="text-muted-foreground">{@description}</p>
      </div>

      <div :if={@loading} class="space-y-6">
        <span role="status" class="sr-only">{dgettext("moja_ui", "Loading")}</span>
        <.skeleton class="h-2 w-full" />
        <div :for={_ <- 1..4} class="flex gap-4">
          <.skeleton class="size-8 shrink-0" />
          <div class="grid flex-1 gap-2">
            <.skeleton class="h-4 w-40" />
            <.skeleton class="h-4 w-full" />
          </div>
        </div>
      </div>

      <div :if={!@loading} class="grid gap-3">
        <div class="flex items-center justify-between gap-4 text-sm">
          <p id={"#{@id}-summary"} role="status" class="font-medium tabular-nums">{@summary}</p>
          <.button
            :if={@on_skip && @now}
            id={"#{@id}-skip"}
            variant="ghost"
            size="sm"
            phx-click={@on_skip}
            phx-target={@target}
            class="-me-3 text-muted-foreground max-sm:h-10"
          >
            {dgettext("moja_ui", "Do this later")}
          </.button>
        </div>
        <.progress value={@done} max={max(@count, 1)} label={@summary} />
      </div>

      <div
        :if={!@loading && !@now}
        id={"#{@id}-ready"}
        class="flex flex-wrap items-center gap-4 rounded-lg bg-muted p-4"
      >
        <.icon name="circle-check" class="size-6 text-success" />
        <p class="min-w-0 flex-1 font-medium">
          {@ready_title || dgettext("moja_ui", "Everything is ready")}
        </p>
        {render_slot(@ready)}
      </div>

      <ol :if={!@loading} class="divide-y border-y">
        <li
          :for={{step, n} <- Enum.with_index(@steps, 1)}
          id={"#{@id}-step-#{step.id}"}
          aria-current={step.id == @now && "step"}
          class="flex gap-4 py-5 max-sm:flex-wrap"
        >
          <span class={[
            "grid size-8 shrink-0 place-items-center rounded-md border text-sm font-medium tabular-nums",
            cond do
              step[:done] -> "border-transparent bg-muted text-muted-foreground"
              step.id == @now -> "border-transparent bg-primary text-primary-foreground"
              true -> "text-muted-foreground"
            end
          ]}>
            <.icon :if={step[:done]} name="check" />
            <.icon :if={!step[:done] && step[:icon]} name={step.icon} />
            <span :if={!step[:done] && !step[:icon]} aria-hidden="true">{n}</span>
          </span>
          <div class="grid min-w-0 flex-1 gap-1 self-center max-sm:basis-[calc(100%-3rem)]">
            <h2 class={["text-sm font-medium", step[:done] && "text-muted-foreground"]}>
              {step.title}
              <span :if={step[:done]} class="sr-only">{dgettext("moja_ui", "Done")}</span>
              <span
                :if={step[:note] && !step[:done]}
                class="ms-1 font-normal whitespace-nowrap text-muted-foreground"
              >
                {step.note}
              </span>
            </h2>
            <p :if={step[:description] && !step[:done]} class="text-sm text-muted-foreground">
              {step.description}
            </p>
          </div>
          <.button
            :if={!step[:done]}
            id={"#{@id}-step-#{step.id}-button"}
            variant={if step.id == @now, do: "default", else: "outline"}
            size="sm"
            {to(step, @on_step, @target)}
            class="self-center max-sm:ms-12 max-sm:h-10"
          >
            {step.action}
          </.button>
        </li>
      </ol>

      <div :if={@help != []} class="grid gap-3">
        <h2 class="text-sm font-medium">{dgettext("moja_ui", "Need help?")}</h2>
        {render_slot(@help)}
      </div>
    </div>
    """
  end

  defp to(step, on_step, target) do
    case for(k <- [:navigate, :patch, :href], v = step[k], do: {k, v}) do
      [] -> ["phx-click": on_step, "phx-target": target, "phx-value-id": step.id]
      link -> link
    end
  end
end
