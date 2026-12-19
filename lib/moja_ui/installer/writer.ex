defmodule MojaUI.Installer.Writer do
  @moduledoc """
  Writes the installer's planned files into the host, or only prints them.

  A plan is a list of `{relative_path, content}`. Every task builds its whole plan
  in memory first and checks it, then hands it here, so a refused file means
  nothing at all was written.

  With `dry_run: true` each write is printed (`* would create`, `* would
  update`) and nothing touches the disk. A file whose content is already the
  planned content is left alone and reported as `* unchanged`.
  """

  @type plan :: [{Path.t(), iodata()}]

  @doc """
  Applies a plan under `root`. Returns the relative paths that were (or, in a
  dry run, would be) created or changed.

  Options: `:dry_run` (default `false`), `:quiet` (do not print unchanged files).
  """
  @spec apply(Path.t(), plan(), keyword()) :: [Path.t()]
  def apply(root, plan, opts \\ []) do
    dry_run = Keyword.get(opts, :dry_run, false)
    quiet = Keyword.get(opts, :quiet, false)

    plan
    |> dedupe()
    |> Enum.flat_map(fn {rel, content} ->
      content = IO.iodata_to_binary(content)
      full = Path.join(root, rel)

      action =
        case File.read(full) do
          {:ok, ^content} -> :unchanged
          {:ok, _} -> :update
          {:error, _} -> :create
        end

      case {action, dry_run} do
        {:unchanged, _} ->
          unless quiet, do: info("* unchanged " <> rel)
          []

        {_, true} ->
          info("* would #{action} " <> rel)
          [rel]

        {_, false} ->
          File.mkdir_p!(Path.dirname(full))
          File.write!(full, content)
          info("* #{verb(action)} " <> rel)
          [rel]
      end
    end)
  end

  @doc "Reads a file relative to `root`, or returns `nil` when it is missing."
  @spec read(Path.t(), Path.t()) :: String.t() | nil
  def read(root, rel) do
    case File.read(Path.join(root, rel)) do
      {:ok, body} -> body
      {:error, _} -> nil
    end
  end

  # The last write to a path wins; the order of first appearance is kept.
  defp dedupe(plan) do
    last = Map.new(plan, fn {rel, content} -> {rel, content} end)

    plan
    |> Enum.map(&elem(&1, 0))
    |> Enum.uniq()
    |> Enum.map(&{&1, Map.fetch!(last, &1)})
  end

  defp verb(:create), do: "creating"
  defp verb(:update), do: "updating"

  defp info(message), do: Mix.shell().info(message)
end
