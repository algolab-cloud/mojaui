defmodule MojaUIDocs.Components.RatingTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Rating

  defp rating(extra) do
    assigns = %{extra: Map.merge(%{id: "r", label: "Score"}, Map.new(extra))}

    rendered_to_string(~H"""
    <Rating.rating {@extra} />
    """)
  end

  defp count(html, selector),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> Enum.count()

  defp fills(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("[data-fill]")
    |> LazyHTML.attribute("data-fill")
  end

  test "giving a rating needs an id and a name" do
    assigns = %{}

    assert_raise ArgumentError, ~r/`field` or `id`/, fn ->
      rendered_to_string(~H"""
      <Rating.rating label="x" />
      """)
    end

    assert_raise ArgumentError, ~r/accessible name/, fn ->
      rendered_to_string(~H"""
      <Rating.rating id="x" />
      """)
    end
  end

  test "is a radio group of max stars that submits one number" do
    html = rating(name: "score", value: 3)

    assert attr_of(html, "#r", "role") == "radiogroup"
    assert attr_of(html, "#r", "aria-label") == "Score"
    assert count(html, "input[type=radio]") == 5
    assert attr_of(html, "#r-3", "checked") == ""
    assert attr_of(html, "#r-4", "checked") == nil
    assert attr_of(html, "input[type=hidden]", "name") == "score"
    assert attr_of(html, "input[type=hidden]", "value") == ""
    assert count(rating(max: 10), "input[data-star]") == 10
  end

  test "the stars are named in both languages" do
    assert with_locale("en", fn -> attr_of(rating([]), "#r-1", "aria-label") end) == "1 star"
    assert with_locale("en", fn -> attr_of(rating([]), "#r-2", "aria-label") end) == "2 stars"
    assert with_locale("sw", fn -> attr_of(rating([]), "#r-2", "aria-label") end) == "Nyota 2"
  end

  test "clearable adds an empty choice, not when disabled" do
    html = with_locale("en", fn -> rating(clearable: true, name: "score") end)

    assert attr_of(html, "#r-clear", "value") == ""
    assert attr_of(html, "#r-clear", "aria-label") == "No rating"
    refute rating([]) =~ "r-clear"
    refute rating(clearable: true, disabled: true) =~ "r-clear"
  end

  test "read-only is a named picture in half stars" do
    html = with_locale("en", fn -> rating(value: 3.3, readonly: true) end)

    assert attr_of(html, "#r", "role") == "img"
    assert attr_of(html, "#r", "aria-label") == "Score: 3.5 out of 5"
    assert fills(html) == ~w(full full full half empty)
    refute html =~ "type=\"radio\""

    assert with_locale("sw", fn ->
             attr_of(rating(value: 4, readonly: true), "#r", "aria-label")
           end) == "Score: 4 kati ya 5"

    assert with_locale("en", fn -> attr_of(rating(readonly: true), "#r", "aria-label") end) ==
             "Score: No rating"

    assert fills(rating(value: 9, readonly: true)) == ~w(full full full full full)
  end

  test "read-only still sends its value when it has a name" do
    html = rating(value: 4.5, readonly: true, name: "score")

    assert attr_of(html, "input[type=hidden]", "value") == "4.5"
  end

  test "with a field: names, and aria-invalid once used" do
    assigns = %{
      form: to_form(%{"score" => "2"}, as: "visit", errors: [score: {"is low", []}])
    }

    html =
      rendered_to_string(~H"""
      <Rating.rating field={@form[:score]} label="Score" />
      """)

    assert attr_of(html, "#visit_score", "aria-invalid") == "true"
    assert attr_of(html, "#visit_score-2", "checked") == ""
    assert attr_of(html, "#visit_score-2", "name") == "visit[score]"
  end

  test "the hook compares the server's value, rounded to a star" do
    html = rating(id: "r", label: "Score", value: "3.6")

    assert attr_of(html, "#r", "phx-hook") =~ "Rating"
    assert attr_of(html, "#r", "data-moja-value") == "4"
    assert attr_of(rating(id: "r", label: "Score"), "#r", "data-moja-value") == nil
  end

  test "the examples render" do
    alias MojaUI.Examples.Rating.{Basic, Form, Readonly, ServerValue, Submit}

    with_locale("sw", fn ->
      assert render_component(Basic, id: "example") =~ "Chumba"
      assert render_component(Form, id: "example") =~ "Ziara yako"
      assert render_component(Readonly, id: "example") =~ "Maegesho"
      assert render_component(ServerValue, id: "example") =~ "Weka 4"
      assert render_component(Submit, id: "example") =~ "Alama yako"
    end)
  end
end
