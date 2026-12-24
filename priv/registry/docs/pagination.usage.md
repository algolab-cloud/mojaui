## Usage

Links take `patch`, `navigate` or `href`, so the page can live in the address.

```heex
<.pagination>
  <.pagination_content>
    <.pagination_item><.pagination_previous patch="?page=1" /></.pagination_item>
    <.pagination_item><.pagination_link patch="?page=2" current>2</.pagination_link></.pagination_item>
    <.pagination_item><.pagination_next patch="?page=3" /></.pagination_item>
  </.pagination_content>
</.pagination>
```

## Composition

```text
pagination
└── pagination_content
    └── pagination_item
        ├── pagination_previous / pagination_next
        ├── pagination_link
        └── pagination_ellipsis
```
