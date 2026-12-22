defmodule MojaUIDocs.Components.PasswordInputTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.PasswordInput

  defp password(extra) do
    assigns = %{extra: Map.new(extra)}

    rendered_to_string(~H"""
    <PasswordInput.password_input id="pw" {@extra} />
    """)
  end

  test "needs an id or a field" do
    assigns = %{}

    assert_raise ArgumentError, ~r/needs an `id`/, fn ->
      rendered_to_string(~H"""
      <PasswordInput.password_input name="password" />
      """)
    end
  end

  test "is a password field in the box of an input, with a toggle button" do
    html = password(name: "password", value: "secret")

    assert attr_of(html, "input", "type") == "password"
    assert attr_of(html, "input", "name") == "password"
    assert attr_of(html, "input", "value") == "secret"
    assert attr_of(html, "input", "autocomplete") == "current-password"
    assert attr_of(html, "button", "type") == "button"
    assert attr_of(html, "button", "aria-pressed") == "false"
    assert attr_of(html, "button", "aria-controls") == "pw"

    box = classes(html, ~s([data-slot="password-input-box"]))
    assert "h-9" in box
    assert "rounded-md" in box

    assert "h-8" in classes(password(size: "sm"), ~s([data-slot="password-input-box"]))
  end

  test "autocomplete can be given, and disabled disables both" do
    html = password(autocomplete: "new-password", disabled: true)

    assert attr_of(html, "input", "autocomplete") == "new-password"
    assert attr_of(html, "input", "disabled") == ""
    assert attr_of(html, "button", "disabled") == ""
  end

  test "no strength line unless the server gives a level" do
    html = password([])

    refute html =~ "password-strength"
    assert attr_of(html, "input", "aria-describedby") == nil
  end

  test "a level is said in words and describes the input" do
    html =
      with_locale("en", fn -> password(strength: 2, "aria-describedby": "pw-description") end)

    assert attr_of(html, "input", "aria-describedby") == "pw-description pw-strength"
    assert attr_of(html, ~s([data-slot="password-strength"]), "data-level") == "2"
    assert html =~ "Password strength:"
    assert html =~ "Fair"

    sw = with_locale("sw", fn -> password(strength: 4) end)
    assert sw =~ "Imara"
    assert sw =~ "Nguvu ya nenosiri:"
  end

  test "level 0 draws an empty line with no words" do
    html = with_locale("en", fn -> password(strength: 0) end)

    assert html =~ "password-strength"
    refute html =~ "Password strength:"
  end

  test "the button and the notice are in both languages" do
    en = with_locale("en", fn -> password([]) end)
    sw = with_locale("sw", fn -> password([]) end)

    assert attr_of(en, "button", "aria-label") == "Show password"
    assert en =~ "Caps Lock is on"
    assert attr_of(sw, "button", "aria-label") == "Onyesha nenosiri"
    assert sw =~ "Caps Lock imewashwa"
  end

  test "with a field: id, name, and aria-invalid once used" do
    assigns = %{
      form: to_form(%{"password" => "a"}, as: "account", errors: [password: {"is short", []}])
    }

    html =
      rendered_to_string(~H"""
      <PasswordInput.password_input field={@form[:password]} />
      """)

    assert attr_of(html, "input", "id") == "account_password"
    assert attr_of(html, "input", "name") == "account[password]"
    assert attr_of(html, "input", "aria-invalid") == "true"
    assert attr_of(html, "#account_password-root", "phx-hook") =~ ~r/\.PasswordInput$/
  end

  test "the examples render" do
    alias MojaUI.Examples.PasswordInput.{Basic, Disabled, Form, Strength}

    with_locale("sw", fn ->
      assert render_component(Basic, id: "example") =~ "Nenosiri"
      assert render_component(Disabled, id: "example") =~ "Nenosiri"
      assert render_component(Form, id: "example") =~ "Nenosiri jipya"
      assert render_component(Strength, id: "example") =~ "password-strength"
    end)
  end
end
