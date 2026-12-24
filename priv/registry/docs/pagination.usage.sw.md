## Matumizi

Viungo vinapokea `patch`, `navigate` au `href`, ili ukurasa uweze kukaa kwenye anwani.

```heex
<.pagination>
  <.pagination_content>
    <.pagination_item><.pagination_previous patch="?page=1" /></.pagination_item>
    <.pagination_item><.pagination_link patch="?page=2" current>2</.pagination_link></.pagination_item>
    <.pagination_item><.pagination_next patch="?page=3" /></.pagination_item>
  </.pagination_content>
</.pagination>
```

## Muundo

```text
pagination
└── pagination_content
    └── pagination_item
        ├── pagination_previous / pagination_next
        ├── pagination_link
        └── pagination_ellipsis
```
