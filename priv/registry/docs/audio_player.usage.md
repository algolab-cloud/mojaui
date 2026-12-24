## Usage

```heex
<.audio_player id="greeting" src={@url} label="Greeting" />
```

`compact` makes a row for a list. Give `duration` when the server knows it.

## Accessibility

Give each player a `label` that says which recording it is, so several players in a list can be told apart.

## Player or attachment

Use `audio_player` to listen on the page. Use `attachment` for a file that is only downloaded or removed.
