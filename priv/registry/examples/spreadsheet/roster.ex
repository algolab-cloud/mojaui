defmodule MojaUI.Examples.Spreadsheet.Roster do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Spreadsheet

  alias MojaUI.TableQuery

  @days ~w(mon tue wed thu fri)

  def title, do: dgettext("examples", "Shifts to fill in")

  def description,
    do:
      dgettext(
        "examples",
        "Write M, E or N, or leave the day free. Choose a few cells and press Control and D to fill them down. There is no night on Friday, and the server says so."
      )

  def mount(socket), do: {:ok, assign(socket, table: TableQuery.new())}

  def handle_event("edit", params, socket),
    do:
      {:noreply,
       update(
         socket,
         :table,
         &TableQuery.edit(&1, params, fn _id, day, text -> check(day, text) end)
       )}

  def handle_event("undo", params, socket),
    do:
      {:noreply,
       update(
         socket,
         :table,
         &TableQuery.undo(&1, params, fn _id, day, text -> check(day, text) end)
       )}

  defp check(day, text) when day in @days do
    case {day, text |> String.trim() |> String.upcase()} do
      {_day, ""} -> {:ok, nil}
      {"fri", "N"} -> {:error, dgettext("examples", "There is no night on Friday.")}
      {_day, shift} when shift in ~w(M E N) -> {:ok, shift}
      _ -> {:error, dgettext("examples", "Write M, E or N.")}
    end
  end

  defp check(_day, _text), do: {:error, dgettext("examples", "This cannot be changed.")}

  defp people do
    [
      %{
        id: "1",
        name: dgettext("examples", "Counter 1"),
        mon: "M",
        tue: "M",
        wed: "E",
        thu: "E",
        fri: nil
      },
      %{
        id: "2",
        name: dgettext("examples", "Counter 2"),
        mon: "E",
        tue: "E",
        wed: "N",
        thu: nil,
        fri: "M"
      },
      %{
        id: "3",
        name: dgettext("examples", "Store"),
        mon: "N",
        tue: nil,
        wed: "M",
        thu: "M",
        fri: "E"
      },
      %{
        id: "4",
        name: dgettext("examples", "Delivery"),
        mon: nil,
        tue: "N",
        wed: nil,
        thu: "M",
        fri: "M"
      }
    ]
  end

  defp days do
    [
      {"mon", dgettext("examples", "Monday")},
      {"tue", dgettext("examples", "Tuesday")},
      {"wed", dgettext("examples", "Wednesday")},
      {"thu", dgettext("examples", "Thursday")},
      {"fri", dgettext("examples", "Friday")}
    ]
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.spreadsheet
        id="roster"
        label={dgettext("examples", "Shifts of the week")}
        rows={people()}
        query={@table}
        on_edit="edit"
        on_undo="undo"
        target={@myself}
      >
        <:col :let={p} label={dgettext("examples", "Place")} width={128}>{p.name}</:col>
        <:col :for={{key, name} <- days()} label={name} key={key} kind="text" width={104} />
      </.spreadsheet>
    </div>
    """
  end
end
