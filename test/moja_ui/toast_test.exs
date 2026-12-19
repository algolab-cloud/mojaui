defmodule MojaUI.ToastTest do
  use ExUnit.Case, async: true
  doctest MojaUI.Toast

  alias MojaUI.Toast
  alias Phoenix.LiveView.{Socket, Utils}

  defp socket, do: %Socket{}

  describe "payload/2" do
    test "the title alone" do
      assert Toast.payload("Saved") == %{title: "Saved"}
    end

    test "every option" do
      assert Toast.payload("Archived",
               description: "One message",
               variant: "success",
               duration: 2000,
               id: :archive,
               action: [label: "Undo", event: "undo", target: "#inbox"]
             ) == %{
               title: "Archived",
               description: "One message",
               variant: "success",
               duration: 2000,
               id: "archive",
               action: %{label: "Undo", event: "undo", target: "#inbox"}
             }
    end

    test "atoms for the variant, :infinity for the duration, a map for the action" do
      payload =
        Toast.payload("Saving",
          variant: :loading,
          duration: :infinity,
          action: %{"label" => "Stop", "event" => "stop"}
        )

      assert payload.variant == "loading"
      assert payload.duration == "infinity"
      assert payload.action == %{label: "Stop", event: "stop"}
    end

    test "an unknown variant raises" do
      assert_raise ArgumentError, ~r/unknown variant "danger"/, fn ->
        Toast.payload("x", variant: "danger")
      end
    end

    test "a bad duration raises" do
      assert_raise ArgumentError, ~r/duration/, fn -> Toast.payload("x", duration: 0) end
      assert_raise ArgumentError, ~r/duration/, fn -> Toast.payload("x", duration: "4s") end
    end

    test "an action without a label or an event raises" do
      assert_raise ArgumentError, ~r/label and event/, fn ->
        Toast.payload("x", action: [label: "Undo"])
      end

      assert_raise ArgumentError, ~r/keyword list or a map/, fn ->
        Toast.payload("x", action: "undo")
      end
    end

    test "a description that is not a string raises" do
      assert_raise ArgumentError, ~r/description/, fn -> Toast.payload("x", description: 1) end
    end
  end

  describe "push/3 and dismiss/2" do
    test "push sends the moja:toast event with the payload" do
      socket = Toast.push(socket(), "Saved", variant: "success")

      assert Utils.get_push_events(socket) == [
               ["moja:toast", %{title: "Saved", variant: "success"}]
             ]

      assert Toast.event() == "moja:toast"
    end

    test "dismiss sends moja:toast-dismiss with the id as a string" do
      socket = Toast.dismiss(socket(), :upload)
      assert Utils.get_push_events(socket) == [["moja:toast-dismiss", %{id: "upload"}]]
    end
  end
end
