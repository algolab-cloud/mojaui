defmodule MojaUIDocs.PlainWordsTest do
  # What a reader meets (component texts, their code, the guides) speaks of the
  # library only: no notes to ourselves, no numbers of our own lists.
  use ExUnit.Case, async: true

  @root Path.expand("../../..", __DIR__)
  @files ~w(
    priv/registry/components/*.ex priv/registry/docs/*.md priv/registry/examples/**/*.ex
    priv/registry/theme/*.css docs/priv/guides/**/*.md
  )
  @ours ~r"""
    docs/decisions | \b[MPR]\d-\d\d\b | \bQ\d-
    | \b[Cc]lass(?:es)?\ [ABC]\b | \b[Dd]araja\ [ABC]\b
    | Strategy: | Mkakati: | \bthe\ plan\b(?!') | MojaUIDocsWeb
  """x

  test "nothing a reader sees speaks of our own notes" do
    files = Enum.flat_map(@files, &Path.wildcard(Path.join(@root, &1)))
    assert length(files) > 400

    found =
      for file <- files,
          {line, n} <- file |> File.read!() |> String.split("\n") |> Enum.with_index(1),
          line =~ @ours,
          do: "#{Path.relative_to(file, @root)}:#{n}: #{String.trim(line)}"

    assert found == [], Enum.join(found, "\n")
  end
end
