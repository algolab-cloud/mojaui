defmodule MojaUIDocs.Components.QuestionnaireTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Questionnaire

  defp render_q(extra \\ [], params \\ %{}, errors \\ []) do
    assigns = %{extra: extra, form: to_form(params, as: "q", errors: errors)}

    rendered_to_string(~H"""
    <.questionnaire
      id="q"
      for={@form}
      on_change="change"
      on_step="step"
      on_submit="save"
      target="#host"
      {@extra}
    >
      <:question
        field={:role}
        title="Role?"
        options={[{"Design", :design}, {"Build", "build"}]}
        required
      />
      <:question
        field={:tools}
        type="multiple"
        title="Tools?"
        description="Pick any"
        options={[%{label: "Chat", value: "chat", description: "Talk"}, {"Mail", "mail"}]}
      />
      <:question field={:notes} type="text" title="Notes?" placeholder="Type" />
    </.questionnaire>
    """)
  end

  defp has?(html, selector),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> Enum.any?()

  test "only the current question shows, and the others keep their fields" do
    html = render_q(step: 2)

    assert has?(html, "#q-role[hidden]")
    refute has?(html, "#q-tools[hidden]")
    assert has?(html, "#q-notes[hidden]")
    assert has?(html, ~s(#q-role input[type=radio][name="q[role]"][value=design]))
    assert has?(html, ~s(#q-tools input[type=checkbox][name="q[tools][]"][value=chat]))
    assert has?(html, ~s(#q-notes textarea[name="q[notes]"]))
  end

  test "a bar and movement only when asked; the bar is not read a second time" do
    refute has?(render_q(), "[data-slot=progress]")
    refute render_q() =~ "animate-enter"

    html = render_q(step: 2, progress: "bar", animate: true)
    assert has?(html, "[data-slot=questionnaire-bar][aria-hidden=true] [aria-valuenow='2']")
    assert "animate-enter" in classes(html, "#q-tools")
  end

  test "an empty answer is sent too" do
    html = render_q()
    assert has?(html, ~s(#q-role input[type=hidden][name="q[role]"][value=""]))
    assert has?(html, ~s(#q-tools input[type=hidden][name="q[tools][]"][value=""]))
  end

  test "answers come from the form" do
    html = render_q([], %{"role" => "build", "tools" => ["", "mail"], "notes" => "Hello"})
    assert has?(html, "input[value=build][checked]")
    refute has?(html, "input[value=design][checked]")
    assert has?(html, "input[value=mail][checked]")
    refute has?(html, "input[value=chat][checked]")
    assert html =~ "Hello"
  end

  test "the form carries the step, and recovery goes to on_step" do
    html = render_q(step: 2)
    assert attr_of(html, "form", "phx-auto-recover") == "step"
    assert attr_of(html, "form", "phx-change") == "change"
    assert attr_of(html, "form", "phx-submit") =~ ~s("value":{"step":"3"})
    assert attr_of(html, "form", "phx-target") == "#host"
    assert attr_of(html, "form > input[name=step]", "value") == "2"
    # A name here crashes WebKit on Enter (see next/2).
    refute attr_of(html, "#q-next", "name")
    assert attr_of(html, "#q-previous", "phx-value-step") == "1"
    assert attr_of(html, "#q-previous", "type") == "button"
    assert attr_of(html, "#q-skip", "phx-value-step") == "3"
    assert attr_of(html, "#q-skip", "phx-value-skip") == "tools"
  end

  test "the first step has no Previous, a required one no Skip, the last one submits" do
    first = render_q()
    refute has?(first, "#q-previous")
    refute has?(first, "#q-skip")

    last = render_q(step: 3)
    refute has?(last, "#q-skip")
    assert attr_of(last, "form", "phx-submit") == "save"
  end

  test "a step outside the questions is held at the nearest one" do
    assert attr_of(render_q(step: 9), "form", "data-step") == "3"
    assert attr_of(render_q(step: 0), "form", "data-step") == "1"
  end

  test "a used field shows its error, joined to every answer" do
    errors = [role: {"can't be blank", []}]
    html = render_q([], %{"role" => ""}, errors)
    assert has?(html, "#q-role-error[role=alert]")
    assert attr_of(html, "#q-role-0", "aria-describedby") == "q-role-error"
    assert attr_of(html, "#q-role-0", "aria-invalid") == "true"

    refute has?(render_q([], %{}, errors), "#q-role-error")
  end

  test "the question is described by its progress and description" do
    html = render_q()
    assert attr_of(html, "#q-tools", "aria-describedby") == "q-progress q-tools-description"
    assert attr_of(html, "#q-role", "aria-describedby") == "q-progress"
    assert "rounded-md" in classes(html, "[data-slot=questionnaire-choice]")
  end

  test "a choice question without options raises" do
    assigns = %{form: to_form(%{}, as: "q")}

    assert_raise ArgumentError, ~r/:role is a choice, so it needs `options`/, fn ->
      rendered_to_string(~H"""
      <.questionnaire id="q" for={@form} on_change="c" on_step="s" on_submit="d">
        <:question field={:role} title="Role?" />
      </.questionnaire>
      """)
    end
  end

  test "English text" do
    with_locale("en", fn ->
      html = render_q(step: 2)
      assert html =~ "Question 2 of 3"
      for word <- ~w(Previous Skip Next), do: assert(html =~ word)
      assert render_q(step: 3) =~ "Submit"
      assert render_q(step: 3, submit_label: "Send") =~ "Send"
    end)
  end

  test "Kiswahili text" do
    with_locale("sw", fn ->
      html = render_q(step: 2)
      assert html =~ "Swali la 2 kati ya 3"
      for word <- ~w(Iliyotangulia Ruka Inayofuata), do: assert(html =~ word)
      assert render_q(step: 3) =~ "Wasilisha"
    end)
  end
end
