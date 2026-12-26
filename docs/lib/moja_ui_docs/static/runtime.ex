defmodule MojaUIDocs.Static.Runtime do
  @moduledoc """
  What the browser's runtime (`assets/static/*.js`) has, for `MojaUIDocs.Static.Compiler`: its
  own functions, and the parts of a server that no page needs.
  """

  @dir Path.expand("../../../assets/static", __DIR__)
  @files ~w(natives.js process.js server.js)
  for file <- @files, do: @external_resource(Path.join(@dir, file))

  @functions (for file <- @files,
                  text = File.read!(Path.join(@dir, file)),
                  part <- text |> String.split(~r/^native\("/m) |> tl(),
                  [name, rest] = String.split(part, "\"", parts: 2),
                  body = rest |> String.split(~r/^\}\)/m) |> hd(),
                  [_, fun, arity] <- Regex.scan(~r/^  "(.+?)\/(\d+)":/m, body) do
                {String.to_atom(name), String.to_atom(fun), String.to_integer(arity)}
              end)

  @doc "The functions written by hand in JavaScript, as `{module, function, arity}`."
  def natives, do: @functions

  @doc "Names that the runtime itself calls in a module it is given."
  def names do
    [
      init: 1,
      handle_call: 3,
      handle_cast: 2,
      handle_info: 2,
      start_link: 1,
      to_string: 1,
      join: 3,
      handle_in: 3
    ]
  end

  # Modules whose functions are called through a variable, besides the site's own, protocols,
  # structs and exceptions: `Enum.sort(dates, Date)`, `value.__struct__.fetch(…)`.
  @by_name [Map, Keyword, Date, Time, DateTime, NaiveDateTime, Calendar.ISO, MapSet] ++
             [Phoenix.LiveView.UploadChannel, Phoenix.LiveView.UploadTmpFileWriter]

  @doc "Whether a call to a module only known at run time may go to this one."
  def dynamic?(m) do
    own?(m) or m in @by_name or
      (Code.ensure_loaded?(m) and
         (function_exported?(m, :__impl__, 1) or function_exported?(m, :__struct__, 0)))
  end

  @doc "Whether a module is the site's own code, and not the framework's."
  def own?(m), do: match?("Elixir.MojaUI" <> _, Atom.to_string(m))

  @doc """
  Parts of a server. The framework can reach them on paths that a page never takes (a code
  reload, a signed token, a crash report). The site's own code may not call them: the export
  stops there and names the line.
  """
  def absent do
    [
      # Files, processes of the system, sockets
      [File, IO.Stream, File.Stream, Plug.Upload, :file, :io, :gen_tcp, :global],
      [Task, Task.Supervisor, Phoenix.LiveView.Async, :gen, :gen_server, :proc_lib, :sys],
      for(
        {f, a} <- [expand: 1, expand: 2, absname: 1, wildcard: 1, wildcard: 2, relative_to_cwd: 1],
        do: {Path, f, a}
      ),
      # Compiling and reloading code
      [Mix, Mix.Project, Code, Protocol, Kernel.Typespec, Macro.Env, Module.ParallelChecker],
      [Phoenix.CodeReloader, Phoenix.CodeReloader.Server, Gettext.Backend, Phoenix.Template],
      [:code, :compile, :epp, :erl_anno, :erl_eval, :elixir_config, :elixir_errors],
      [:elixir_erl_pass, :erl_features, {:elixir_aliases, :inspect, 1}, {Process, :info, 2}],
      [{System, :cmd, 2}, {System, :cmd, 3}, {Exception, :format_stacktrace_entry, 1}],
      # Signatures: a page has nobody to prove anything to
      [Phoenix.Token, Plug.Crypto, Plug.CSRFProtection, Plug.Exception],
      # Logs, and terms as text (`inspect/1` is the runtime's own)
      [:logger, Inspect, Inspect.Algebra, :io_lib_pretty, :io_lib_format, :io_lib],
      # JSON is the browser's
      [Jason.Encode, Jason.Encoder, Jason.Decoder, JSON.Encoder, :json],
      # The first form of sets, long out of use
      [HashDict, HashSet, Dict, :Dict],
      [Enumerable.HashDict, Enumerable.HashSet, Collectable.HashDict, Collectable.HashSet],
      [Enumerable.File.Stream, Collectable.File.Stream, Enumerable.IO.Stream],
      [Collectable.IO.Stream, Enumerable.GenEvent.Stream, Phoenix.Controller, Phoenix.Router]
    ]
    |> List.flatten()
  end
end
