## Usage

Give every item a `value`, and the swap the one that shows. The server owns it.

```heex
<.swap value="on">
  <:item value="on"><.icon name="bell" /></:item>
  <:item value="off"><.icon name="x" /></:item>
</.swap>
```

`effect` says how it changes: `fade`, `scale` or `slide`.

```heex
<.swap value="saved" effect="slide" align="start">
  <:item value="editing">Not saved</:item>
  <:item value="saved">Saved</:item>
</.swap>
```

## The name of a button

An item that does not show is not read out. In a button with an `aria-label`, change that name together with `value`. Where the change is news in itself, put the swap in a `role="status"` region.

## Swap or button

`button/1` has this built in for its own states: set its `state`.
