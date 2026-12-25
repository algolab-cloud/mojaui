defmodule MojaUIDocs.Components.TraceTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Trace

  defp render_trace do
    assigns = %{}

    rendered_to_string(~H"""
    <.trace label="Steps" class="mt-2">
      <.trace_step id="search" title="Search" duration="1.2 s" open>
        <.trace>
          <.trace_step title="Read" status="error" />
        </.trace>
      </.trace_step>
      <.trace_step id="write" title="Write" status="running" />
      <.trace_step title="Check" status="pending" />
    </.trace>
    """)
  end

  defp has?(html, selector),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> Enum.any?()

  test "steps are a named list, nested in the step they belong to" do
    html = render_trace()
    assert has?(html, "ol[role=list][aria-label=Steps].mt-2 > li#search")
    assert has?(html, "#search details#search-details[open] ol > li[data-status=error]")
    assert has?(html, "#search summary [data-slot=trace-duration]")
  end

  test "a step without content does not open" do
    html = render_trace()
    refute has?(html, "#write details")
    refute has?(html, "#write [data-slot=trace-duration]")
    assert has?(html, "#write svg.animate-spin")
  end

  test "an icon for the kind of step stands in for the status, except while it runs" do
    assigns = %{}

    html =
      with_locale("en", fn ->
        rendered_to_string(~H"""
        <.trace_step id="kind" title="Search" icon="terminal" status="error" />
        <.trace_step id="turning" title="Search" icon="terminal" status="running" />
        <.trace_step id="refused" title="Search" status="skipped" />
        """)
      end)

    assert has?(html, "#kind path[d='m4 17 6-6-6-6']")
    refute has?(html, "#turning path[d='m4 17 6-6-6-6']")
    assert has?(html, "#turning svg.animate-spin")
    assert has?(html, "#refused path[d^='M10.1 2.182']")

    words =
      html |> LazyHTML.from_fragment() |> LazyHTML.query(".sr-only") |> Enum.map(&LazyHTML.text/1)

    assert Enum.map(words, &String.trim/1) == ["Failed", "Running", "Skipped"]
  end

  test "content without an id raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"Search".*needs an `id`/, fn ->
      rendered_to_string(~H"""
      <.trace_step title="Search">Text</.trace_step>
      """)
    end
  end

  test "an unknown status raises" do
    assigns = %{status: "lost"}

    assert_raise ArgumentError, ~r/"lost".*status/, fn ->
      rendered_to_string(~H"""
      <.trace_step title="Search" status={@status} />
      """)
    end
  end

  test "English status" do
    with_locale("en", fn ->
      html = render_trace()

      for word <- ~w(Done Failed Running Waiting),
          do: assert(html =~ ~s( class="sr-only">#{word}</span>))
    end)
  end

  test "Kiswahili status" do
    with_locale("sw", fn ->
      html = render_trace()

      for word <- ~w(Imekamilika Imeshindwa Inaendelea Inasubiri),
          do: assert(html =~ ~s( class="sr-only">#{word}</span>))
    end)
  end

  test "a calm shine passes over the title of a step that runs, and of no other" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.trace>
        <.trace_step id="runs" title="Search" status="running" />
        <.trace_step id="ends" title="Search" status="done" />
      </.trace>
      """)

    title = "[data-slot=trace-title]"
    assert "animate-shimmer" in classes(html, "#runs #{title}")
    assert "motion-reduce:animate-none" in classes(html, "#runs #{title}")
    refute "animate-shimmer" in classes(html, "#ends #{title}")
  end
end
