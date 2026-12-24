defmodule MojaUIDocsWeb.ShowcaseTasks do
  @moduledoc """
  A list of tasks that can be searched, filtered, sorted, selected, changed and
  added to. The list lives as long as the page.
  """
  use Phoenix.LiveComponent
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Badge
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.DataTable
  import MojaUI.Components.Dialog
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Field
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.NativeSelect
  import MojaUI.Components.Toolbar

  alias MojaUI.TableQuery

  @states ~w(todo doing done)
  @levels ~w(high medium low)

  @impl true
  def mount(socket) do
    table = TableQuery.new(page_size: 10, sort_keys: ~w(number title level due))

    {:ok,
     assign(socket,
       table: table,
       tasks: tasks(),
       q: "",
       state: "",
       level: "",
       adding: false,
       draft: %{},
       error: nil,
       said: nil
     )}
  end

  @impl true
  def handle_event("filter", %{"filters" => filters}, socket) do
    {:noreply,
     socket
     |> assign(
       q: filters["q"] || "",
       state: one_of(filters["state"], @states),
       level: one_of(filters["level"], @levels)
     )
     |> first_page()}
  end

  def handle_event("clear", _params, socket),
    do: {:noreply, socket |> assign(q: "", state: "", level: "") |> first_page()}

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("page", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.paginate(&1, params))}

  def handle_event("select", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.select(&1, params))}

  def handle_event("state", %{"value" => value}, socket) do
    with [id, state] when state in @states <- String.split(value, ":") do
      {:noreply, change(socket, [id], &%{&1 | state: state})}
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event("delete", %{"value" => id}, socket), do: {:noreply, delete(socket, [id])}

  def handle_event("bulk-done", _params, socket),
    do: {:noreply, change(socket, selected(socket), &%{&1 | state: "done"})}

  def handle_event("bulk-delete", _params, socket),
    do: {:noreply, delete(socket, selected(socket))}

  def handle_event("adding", %{"open" => open}, socket),
    do: {:noreply, assign(socket, adding: open == true, draft: %{}, error: nil)}

  def handle_event("draft", %{"task" => draft}, socket),
    do: {:noreply, assign(socket, draft: draft, error: socket.assigns.error && problem(draft))}

  def handle_event("add", %{"task" => draft}, socket) do
    if error = problem(draft) do
      {:noreply, assign(socket, draft: draft, error: error)}
    else
      number = socket.assigns.tasks |> Enum.map(& &1.number) |> Enum.max(fn -> 200 end)

      task = %{
        id: number + 1,
        number: number + 1,
        title: String.trim(draft["title"]),
        area: "office",
        state: "todo",
        level: if(draft["level"] in @levels, do: draft["level"], else: "medium"),
        due: ~D[2026-12-31]
      }

      # On top and in sight: the filters could hide it.
      {:noreply,
       socket
       |> assign(tasks: [task | socket.assigns.tasks], q: "", state: "", level: "")
       |> assign(adding: false, draft: %{}, error: nil)
       |> assign(table: TableQuery.new(page_size: 10, sort_keys: ~w(number title level due)))
       |> assign(said: dgettext("pages", "Task added: %{title}", title: task.title))}
    end
  end

  defp one_of(value, allowed), do: if(value in allowed, do: value, else: "")

  # A filter changes which rows there are, so the selection ends with it.
  defp first_page(socket),
    do:
      update(
        socket,
        :table,
        &(&1 |> TableQuery.paginate(1) |> TableQuery.select(%{"none" => ""}))
      )

  defp selected(socket) do
    socket.assigns.table
    |> TableQuery.keep(Enum.map(found(socket.assigns), & &1.id))
    |> TableQuery.selected()
  end

  defp change(socket, ids, fun) do
    tasks =
      Enum.map(socket.assigns.tasks, &if(to_string(&1.id) in ids, do: fun.(&1), else: &1))

    socket
    |> assign(
      tasks: tasks,
      said: dgettext("pages", "Tasks changed: %{count}", count: length(ids))
    )
    |> update(:table, &TableQuery.select(&1, %{"none" => ""}))
  end

  defp delete(socket, ids) do
    socket
    |> assign(tasks: Enum.reject(socket.assigns.tasks, &(to_string(&1.id) in ids)))
    |> assign(said: dgettext("pages", "Tasks deleted: %{count}", count: length(ids)))
    |> update(:table, &TableQuery.select(&1, %{"none" => ""}))
  end

  defp problem(draft) do
    if String.length(String.trim(draft["title"] || "")) < 3,
      do: dgettext("pages", "Write what must be done, in 3 letters or more.")
  end

  defp found(assigns) do
    needle = assigns.q |> String.trim() |> String.downcase()

    for task <- assigns.tasks,
        assigns.state in ["", task.state],
        assigns.level in ["", task.level],
        String.contains?(String.downcase("t-#{task.number} #{task.title}"), needle),
        # `level` sorts by how much it matters, not by its letters.
        do: Map.put(task, :level, {Enum.find_index(@levels, &(&1 == task.level)), task.level})
  end

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        found: found(assigns),
        open: Enum.count(assigns.tasks, &(&1.state != "done")),
        filtered: assigns.q != "" or assigns.state != "" or assigns.level != ""
      )

    ~H"""
    <div id={@id} class="flex flex-col gap-6 rounded-xl border bg-background p-4 shadow-sm sm:p-8">
      <div class="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h2 class="text-2xl font-semibold tracking-tight">{dgettext("pages", "This month")}</h2>
          <p class="mt-1 text-muted-foreground">
            {dgettext("pages", "%{open} of %{all} tasks are still open.",
              open: @open,
              all: length(@tasks)
            )}
          </p>
        </div>
        <.dialog id={"#{@id}-add"} open={@adding} on_open_change="adding" target={@myself}>
          <.dialog_trigger for={"#{@id}-add"}>
            <.icon name="plus" />{dgettext("pages", "Add a task")}
          </.dialog_trigger>
          <.dialog_content for={"#{@id}-add"} class="sm:max-w-md">
            <.dialog_header>
              <.dialog_title for={"#{@id}-add"}>{dgettext("pages", "Add a task")}</.dialog_title>
              <.dialog_description for={"#{@id}-add"}>
                {dgettext("pages", "It goes to the top of the list.")}
              </.dialog_description>
            </.dialog_header>
            <form
              id={"#{@id}-form"}
              class="grid gap-4"
              phx-change="draft"
              phx-submit="add"
              phx-target={@myself}
            >
              <.field
                :let={control}
                id={"#{@id}-title"}
                name="task[title]"
                value={@draft["title"]}
                label={dgettext("pages", "What must be done")}
                errors={List.wrap(@error)}
              >
                <.input {control} autocomplete="off" />
              </.field>
              <.field
                :let={control}
                id={"#{@id}-level"}
                name="task[level]"
                value={@draft["level"] || "medium"}
                label={dgettext("pages", "Priority")}
              >
                <.native_select {control} options={for level <- levels(), do: level} />
              </.field>
            </form>
            <.dialog_footer>
              <.dialog_close for={"#{@id}-add"}>
                <.button variant="outline">{dgettext("pages", "Cancel")}</.button>
              </.dialog_close>
              <.button type="submit" form={"#{@id}-form"}>{dgettext("pages", "Add")}</.button>
            </.dialog_footer>
          </.dialog_content>
        </.dialog>
      </div>

      <.toolbar
        for={to_form(%{}, as: "filters")}
        id={"#{@id}-filters"}
        phx-change="filter"
        phx-submit="filter"
        phx-target={@myself}
        active={@filtered}
        on_clear="clear"
        target={@myself}
      >
        <.toolbar_search
          name="filters[q]"
          value={@q}
          label={dgettext("pages", "Search tasks")}
          placeholder={dgettext("pages", "Search tasks")}
          phx-debounce="150"
          class="w-full sm:w-64"
        />
        <.native_select
          id={"#{@id}-state"}
          wrapper_class="w-full sm:w-44"
          name="filters[state]"
          value={@state}
          aria-label={dgettext("pages", "Status")}
          options={[{dgettext("pages", "Every status"), ""} | states()]}
        />
        <.native_select
          id={"#{@id}-filter-level"}
          wrapper_class="w-full sm:w-44"
          name="filters[level]"
          value={@level}
          aria-label={dgettext("pages", "Priority")}
          options={[{dgettext("pages", "Every priority"), ""} | levels()]}
        />
      </.toolbar>

      <.data_table
        id={"#{@id}-list"}
        label={dgettext("pages", "Tasks")}
        rows={@found}
        query={@table}
        on_sort="sort"
        on_page="page"
        on_select="select"
        target={@myself}
      >
        <:col
          :let={task}
          label={dgettext("pages", "Task")}
          sort_key="number"
          class="text-muted-foreground tabular-nums"
        >
          {"T-#{task.number}"}
        </:col>
        <:col
          :let={task}
          label={dgettext("pages", "Title")}
          sort_key="title"
          mobile="title"
          class="font-medium whitespace-normal"
        >
          <span class="flex items-center gap-2">
            <.badge variant="outline" class="max-lg:hidden">{area(task.area)}</.badge>
            <span class={task.state == "done" && "text-muted-foreground line-through"}>
              {task.title}
            </span>
          </span>
        </:col>
        <:col :let={task} label={dgettext("pages", "Status")}>
          <span class="inline-flex items-center gap-2">
            <.icon name={state_icon(task.state)} class="size-4 text-muted-foreground" />
            {name(states(), task.state)}
          </span>
        </:col>
        <:col :let={task} label={dgettext("pages", "Priority")} sort_key="level">
          <span class="inline-flex items-center gap-2">
            <.icon name={level_icon(elem(task.level, 1))} class="size-4 text-muted-foreground" />
            {name(levels(), elem(task.level, 1))}
          </span>
        </:col>
        <:col :let={task} label={dgettext("pages", "Due")} sort_key="due" class="tabular-nums">
          {Calendar.strftime(task.due, "%d/%m/%Y")}
        </:col>
        <:action :let={task}>
          <.dropdown_menu id={"#{@id}-menu-#{task.id}"}>
            <.dropdown_menu_trigger label={
              dgettext("pages", "Actions for T-%{number}", number: task.number)
            } />
            <.dropdown_menu_content align="end" class="w-44">
              <.dropdown_menu_item
                :for={{text, state} <- states()}
                :if={state != task.state}
                on_select="state"
                value={"#{task.id}:#{state}"}
                target={@myself}
              >
                <.icon name={state_icon(state)} />{text}
              </.dropdown_menu_item>
              <.dropdown_menu_separator />
              <.dropdown_menu_item
                variant="destructive"
                on_select="delete"
                value={task.id}
                target={@myself}
              >
                <.icon name="x" />{dgettext("pages", "Delete")}
              </.dropdown_menu_item>
            </.dropdown_menu_content>
          </.dropdown_menu>
        </:action>
        <:bulk>
          <.button variant="outline" size="sm" phx-click="bulk-done" phx-target={@myself}>
            <.icon name="check" />{dgettext("pages", "Done")}
          </.button>
          <.button variant="outline" size="sm" phx-click="bulk-delete" phx-target={@myself}>
            {dgettext("pages", "Delete")}
          </.button>
        </:bulk>
        <:empty
          title={dgettext("pages", "No tasks found")}
          description={dgettext("pages", "Try another word or another status.")}
        />
      </.data_table>
      <p id={"#{@id}-said"} role="status" class="sr-only">{@said}</p>
    </div>
    """
  end

  defp states do
    [
      {dgettext("pages", "To do"), "todo"},
      {dgettext("pages", "In progress"), "doing"},
      {dgettext("pages", "Done"), "done"}
    ]
  end

  defp levels do
    [
      {dgettext("pages", "High"), "high"},
      {dgettext("pages", "Medium"), "medium"},
      {dgettext("pages", "Low"), "low"}
    ]
  end

  defp name(options, value), do: options |> List.keyfind(value, 1) |> elem(0)

  defp state_icon("todo"), do: "circle"
  defp state_icon("doing"), do: "loader-circle"
  defp state_icon("done"), do: "circle-check"

  defp level_icon("high"), do: "arrow-up"
  defp level_icon("medium"), do: "arrow-right"
  defp level_icon("low"), do: "arrow-down"

  defp area("shop"), do: dgettext("pages", "Shop")
  defp area("stock"), do: dgettext("pages", "Stock")
  defp area("office"), do: dgettext("pages", "Office")

  defp tasks do
    [
      {dgettext("pages", "Count the stock in the back room"), "stock", "todo", "high"},
      {dgettext("pages", "Pay the electricity bill"), "office", "done", "high"},
      {dgettext("pages", "Order more printer paper"), "office", "todo", "low"},
      {dgettext("pages", "Call the supplier about the late delivery"), "stock", "doing", "high"},
      {dgettext("pages", "Change the prices in the window"), "shop", "todo", "medium"},
      {dgettext("pages", "Train the new cashier"), "shop", "doing", "medium"},
      {dgettext("pages", "Send the November invoices"), "office", "done", "medium"},
      {dgettext("pages", "Fix the light over the entrance"), "shop", "todo", "medium"},
      {dgettext("pages", "Throw out goods past their date"), "stock", "done", "high"},
      {dgettext("pages", "Plan the opening hours for the holidays"), "shop", "doing", "high"},
      {dgettext("pages", "Answer the messages from the weekend"), "office", "todo", "high"},
      {dgettext("pages", "Clean the cold room"), "stock", "todo", "medium"},
      {dgettext("pages", "Take photos of the new shelves"), "shop", "todo", "low"},
      {dgettext("pages", "Compare the quotes for a new van"), "office", "doing", "low"},
      {dgettext("pages", "Move the drinks next to the till"), "shop", "done", "low"},
      {dgettext("pages", "Make a list of what sells slowly"), "stock", "todo", "medium"},
      {dgettext("pages", "Renew the business licence"), "office", "todo", "high"},
      {dgettext("pages", "Repair the second scale"), "shop", "done", "medium"},
      {dgettext("pages", "Label the new boxes"), "stock", "doing", "low"},
      {dgettext("pages", "Ask customers what they miss"), "shop", "todo", "low"},
      {dgettext("pages", "Check the fire extinguishers"), "office", "todo", "medium"},
      {dgettext("pages", "Return the empty crates"), "stock", "done", "low"},
      {dgettext("pages", "Set up the card reader"), "shop", "done", "high"}
    ]
    |> Enum.with_index()
    |> Enum.map(fn {{title, area, state, level}, i} ->
      %{
        id: 200 - i,
        number: 200 - i,
        title: title,
        area: area,
        state: state,
        level: level,
        due: Date.add(~D[2026-12-03], rem(i * 11, 28))
      }
    end)
  end
end
