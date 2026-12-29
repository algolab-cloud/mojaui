defmodule MojaUIDocs.Components.CopyButtonTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.CopyButton

  test "an icon button is named by its label and carries the value and the words" do
    assigns = %{}
    html = rendered_to_string(~H|<CopyButton.copy_button id="c" value={"a \"b\""} />|)

    assert attr_of(html, "#c", "aria-label") == "Copy"
    assert attr_of(html, "#c", "data-value") == ~s(a "b")
    assert attr_of(html, "#c", "data-done") == "Copied"
    assert attr_of(html, "#c", "data-failed") == "Could not copy"
    assert attr_of(html, "#c-status", "role") == "status"
  end

  test "with the words shown they are the name" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<CopyButton.copy_button id="c" value="x" label="Copy link" show_label />|
      )

    assert attr_of(html, "#c", "aria-label") == nil
    assert html =~ "Copy link"
  end
end
