## Usage

```heex
<.code_block id="install" code="mix deps.get" title="shell" />
```

## Colours

Colours are made on the server. Pass lines that are ready, each a list of `{class, text}` tokens, or a function that makes them:

```heex
<.code_block id="run" code={@code} lines={@coloured_lines} />
<.code_block id="run" code={@code} language="elixir" highlight={&MyApp.Code.highlight/2} />
```

## Changed lines

```heex
<.code_block id="change" code={@diff} diff line_numbers start_line={12} />
```

Each line starts with `+`, `-` or a space. The copy button copies the new version, without the marks.

## Text that streams in

```heex
<.code_block id="answer" code={@text} streaming={@writing} max_lines={12} />
```

Append to `@text` as it arrives. Only the lines that changed are sent to the page.

## Accessibility

The scrolling area takes focus, and a copy is announced to screen readers.
