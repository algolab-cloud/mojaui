defmodule MojaUI.Examples.DataTable.Queue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "A queue with time left")

  def description,
    do:
      dgettext(
        "examples",
        "The most urgent request first. Filter under a heading, and choose what the table shows."
      )

  def tick?, do: true

  def mount(socket) do
    query =
      TableQuery.new(
        sort_by: "left",
        sort_keys: ~w(subject left),
        filter_keys: ~w(subject priority)
      )

    {:ok, assign(socket, tick: 0, table: query)}
  end

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("filter", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.filter(&1, params))}

  def handle_event("view", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.view(&1, params))}

  # The time left is worked out when the table is drawn, from the moment it is due.
  defp requests(tick) do
    for {id, subject, from, priority, seconds} <- [
          {31, dgettext("examples", "The invoice shows the wrong month"), "Amina Juma", "high",
           254},
          {28, dgettext("examples", "A parcel did not arrive"), "Baraka Mushi", "high", -340},
          {35, dgettext("examples", "How do I add a second branch?"), "Neema Kileo", "low",
           13_500},
          {33, dgettext("examples", "The app closes when I print"), "Juma Salim", "normal",
           2_780},
          {30, dgettext("examples", "Change the name on my account"), "Eshe Omari", "normal",
           5_460}
        ],
        do: %{id: id, subject: subject, from: from, priority: priority, left: seconds - tick}
  end

  defp priorities do
    [
      {dgettext("examples", "High"), "high"},
      {dgettext("examples", "Normal"), "normal"},
      {dgettext("examples", "Low priority"), "low"}
    ]
  end

  defp name(priority),
    do: Enum.find_value(priorities(), &(elem(&1, 1) == priority && elem(&1, 0)))

  attr :seconds, :integer, required: true

  defp time_left(assigns) do
    ~H"""
    <span class={[
      "tabular-nums",
      @seconds < 0 && "font-medium text-destructive",
      @seconds in 0..900 && "font-medium text-warning"
    ]}>
      <%= if @seconds < 0 do %>
        {dgettext("examples", "%{time} late", time: clock(-@seconds))}
      <% else %>
        {clock(@seconds)}
      <% end %>
    </span>
    """
  end

  defp clock(seconds) do
    [div(seconds, 3600), seconds |> rem(3600) |> div(60), rem(seconds, 60)]
    |> Enum.map_join(":", &String.pad_leading("#{&1}", 2, "0"))
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.data_table
        id="queue"
        label={dgettext("examples", "Requests")}
        rows={requests(@tick)}
        query={@table}
        variant="frame"
        on_sort="sort"
        on_filter="filter"
        on_view="view"
        target={@myself}
      >
        <:toolbar>
          <h3 class="text-sm font-medium">{dgettext("examples", "Requests")}</h3>
        </:toolbar>
        <:col
          :let={r}
          label={dgettext("examples", "Subject")}
          sort_key="subject"
          filter="text"
          always
          class="font-medium"
        >
          {r.subject}
        </:col>
        <:col :let={r} label={dgettext("examples", "From")} key="from">{r.from}</:col>
        <:col
          :let={r}
          label={dgettext("examples", "Priority")}
          key="priority"
          filter={priorities()}
        >
          <.badge variant={if r.priority == "high", do: "destructive-soft", else: "secondary"}>
            {name(r.priority)}
          </.badge>
        </:col>
        <:col :let={r} label={dgettext("examples", "Time left")} sort_key="left" align="end">
          <.time_left seconds={r.left} />
        </:col>
        <:empty title={dgettext("examples", "No request matches")} />
      </.data_table>
    </div>
    """
  end
end
