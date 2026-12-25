defmodule MojaUIDocs.Components.AppWelcomeTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.AppWelcome

  defp page(extra \\ %{}) do
    assigns =
      Map.merge(
        %{
          steps: [
            %{id: "a", title: "Name", action: "Give", done: true},
            %{id: "b", title: "Add", action: "Add it"},
            %{id: "c", title: "Invite", action: "Ask", navigate: "/people"}
          ]
        },
        extra
      )

    rendered_to_string(~H"""
    <AppWelcome.app_welcome id="w" title="Hello" steps={@steps} on_step="step" on_skip="skip">
      <:ready>Go on</:ready>
    </AppWelcome.app_welcome>
    """)
  end

  test "the first step that is not done is the one to take now" do
    html = with_locale("en", fn -> page() end)
    assert html =~ "1 of 3 done"
    assert attr_of(html, "#w-step-b", "aria-current") == "step"
    assert attr_of(html, "#w-step-c", "aria-current") == nil
    refute html =~ "w-step-a-button"
  end

  test "a step is a link, or sends its id" do
    html = page()
    assert attr_of(html, "#w-step-c-button", "href") == "/people"
    assert attr_of(html, "#w-step-b-button", "phx-click") == "step"
    assert attr_of(html, "#w-step-b-button", "phx-value-id") == "b"
  end

  test "all done: says so, and there is nothing to skip" do
    refute page() =~ "w-ready"
    html = page(%{steps: [%{id: "a", title: "Name", action: "Give", done: true}]})
    assert html =~ "Go on"
    refute html =~ "w-skip"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Do this later" end)
    with_locale("sw", fn -> assert page() =~ "Nitafanya baadaye" end)
  end
end
