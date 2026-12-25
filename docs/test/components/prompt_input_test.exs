defmodule MojaUIDocs.Components.PromptInputTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.PromptInput

  defp has?(html, selector),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> Enum.any?()

  test "a form with a named field and a button that sends" do
    assigns = %{}

    html =
      with_locale("en", fn ->
        rendered_to_string(~H|<.prompt_input id="ask" on_submit="ask" on_stop="stop" />|)
      end)

    assert has?(html, "form#ask[phx-submit=ask]")
    assert has?(html, "textarea#ask-text[name=prompt][aria-label=Message]")
    assert has?(html, "button#ask-send[type=submit][data-state=send][aria-label=Send]")
    refute has?(html, "button[phx-click]")
  end

  test "while busy the same button stops; without on_stop it is disabled" do
    assigns = %{}

    html =
      with_locale("sw", fn ->
        rendered_to_string(~H"""
        <.prompt_input id="a" on_submit="ask" on_stop="stop" target="#x" busy />
        <.prompt_input id="b" on_submit="ask" busy />
        """)
      end)

    assert has?(
             html,
             "#a-send[type=button][data-state=stop][phx-click=stop][phx-target='#x'][aria-label=Simamisha]"
           )

    refute has?(html, "#a-send[disabled]")
    assert has?(html, "#b-send[type=submit][disabled]")
    refute has?(html, "textarea[disabled]")
  end

  test "disabled closes the field and the button" do
    assigns = %{}
    html = rendered_to_string(~H|<.prompt_input id="ask" on_submit="ask" disabled />|)
    assert has?(html, "textarea[disabled]")
    assert has?(html, "#ask-send[disabled]")
  end

  test "a form field gives the name, the value and the error" do
    params = %{"text" => "Hello"}
    form = to_form(params, as: :note, errors: [text: {"is wrong", []}])
    assigns = %{form: form}
    html = rendered_to_string(~H|<.prompt_input field={@form[:text]} on_submit="ask" />|)

    assert has?(html, "form#note_text-form[data-value=Hello]")
    assert has?(html, "textarea[name='note[text]'][aria-invalid=true]")
    assert html =~ "Hello</textarea>"
  end

  test "the slots are inside the form" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.prompt_input id="ask" on_submit="ask" allow_empty data-role="x">
        <:header><i id="file" /></:header>
        <:tools><i id="tool" /></:tools>
      </.prompt_input>
      """)

    assert has?(html, "form[data-allow-empty=true][data-role=x] #file")
    assert has?(html, "form #tool")
  end

  test "neither an id nor a field raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/needs an `id` or a `field`/, fn ->
      rendered_to_string(~H|<.prompt_input on_submit="ask" />|)
    end
  end
end
