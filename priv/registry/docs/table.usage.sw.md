## Matumizi

```heex
<.table label="Ankara">
  <.table_header>
    <.table_row><.table_head>Ankara</.table_head></.table_row>
  </.table_header>
  <.table_body>
    <.table_row><.table_cell>1042</.table_cell></.table_row>
  </.table_body>
</.table>
```

## Muundo

```text
table
├── table_caption
├── table_header
│   └── table_row → table_head
├── table_body
│   └── table_row → table_cell
└── table_footer
```

## Table au data table

`table/1` inachora HTML. Kwa kupanga, kuchuja na kurasa tumia `data_table/1`.
