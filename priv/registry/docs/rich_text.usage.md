## Usage

```heex
<.rich_text id="note" name="note" label="Note" />
```

The form sends the text as a document. Read it with `MojaUI.RichText.cast/1`, which keeps only what is allowed, and store its answer. Then show it anywhere, without JavaScript:

```heex
<.rich_text_content value={%{"type" => "doc", "content" => []}}>Nothing yet</.rich_text_content>
```

Choose the tools for the place. A comment needs few, and what is not in the list cannot be typed or pasted either:

```heex
<.rich_text id="comment" name="comment" label="Comment" tools={~w(bold italic link)} limit={500} counter />
```

## Accessibility

The toolbar is one stop for `Tab`, and `Alt+F10` goes to it from the text. In a list or a table `Tab` has a use of its own: press `Escape` first to leave the editor with it.
