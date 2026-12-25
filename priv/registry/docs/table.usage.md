## Usage

```heex
<.table label="Invoices">
  <.table_header>
    <.table_row><.table_head>Invoice</.table_head></.table_row>
  </.table_header>
  <.table_body>
    <.table_row><.table_cell>1042</.table_cell></.table_row>
  </.table_body>
</.table>
```

## Composition

```text
table
├── table_caption
├── table_header
│   └── table_row → table_head
├── table_body
│   └── table_row → table_cell
└── table_footer
```

## Table or data table

`table/1` draws markup. For sorting, filters and pages use `data_table/1`.
