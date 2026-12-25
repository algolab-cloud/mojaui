defmodule MojaUIDocs.Components.AppInboxTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.AppInbox

  defp page(extra \\ %{}) do
    assigns =
      Map.merge(
        %{
          messages: [
            %{
              id: "1",
              from: "Asha K.",
              subject: "Chairs",
              time: "10:42",
              unread: true,
              patch: "?m=1"
            },
            %{id: "2", from: "Juma R.", subject: "Tables", time: "09:00", patch: "?m=2"}
          ]
        },
        extra
      )

    rendered_to_string(~H"""
    <AppInbox.app_inbox
      id="i"
      folders={[%{id: "in", label: "Incoming", patch: "?f", count: 1}]}
      folder="in"
      messages={@messages}
      message={assigns[:message]}
      back="?f"
      search={assigns[:search]}
      on_search="q"
      loading={assigns[:loading] == true}
      error={assigns[:error]}
      on_retry="again"
    >
      <:body :let={m}>body of {m.id}</:body>
      <:reply :let={m}>reply to {m.id}</:reply>
    </AppInbox.app_inbox>
    """)
  end

  test "the list, with what is unread said in words" do
    html = with_locale("en", fn -> page() end)
    text = &(html |> LazyHTML.from_fragment() |> LazyHTML.query(&1) |> LazyHTML.text())
    assert text.("#i-list-title") =~ "Incoming"
    assert text.("#i-message-1") =~ "Unread"
    refute text.("#i-message-2") =~ "Unread"
    assert html =~ "Choose a message to read it here."
  end

  test "the open message, the way back and the reply" do
    html = page(%{message: %{id: "2", from: "Juma R.", subject: "Tables", time: "09:00"}})
    assert html =~ "body of 2" and html =~ "reply to 2"
    assert attr_of(html, "#i-back", "href") == "?f"
    assert attr_of(html, "#i-message-2", "aria-current") == "true"
    assert attr_of(html, "#i-message-1", "aria-current") == nil
  end

  test "empty, nothing found, loading and an error each say so" do
    with_locale("en", fn ->
      assert page(%{messages: []}) =~ "No messages"
      assert page(%{messages: [], search: "x"}) =~ "No message fits"
      refute page(%{loading: true}) =~ "Chairs"
      html = page(%{error: "Broken"})
      assert html =~ "Broken" and html =~ ~s(phx-click="again")
    end)
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Choose a message" end)
    with_locale("sw", fn -> assert page() =~ "Chagua ujumbe" end)
  end
end
