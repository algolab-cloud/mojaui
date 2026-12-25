## Usage

Three states a list needs before it has rows: loading, empty and failed.

```heex
<.list_skeleton rows={3} />
<.list_empty title="No orders yet" description="New orders appear here." />
<.list_error on_retry="reload" />
```

## Choosing

Show `list_skeleton/1` while you wait, `list_empty/1` when the answer is nothing, and `list_error/1` when there is no answer.
