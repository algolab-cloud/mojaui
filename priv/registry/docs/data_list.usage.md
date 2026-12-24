## Usage

```heex
<.data_list id="calls">
  <.data_list_item title="Neema Kileo" value="2:14" />
</.data_list>
```

Each item takes a title, a value, `sub`, `:meta` and footer slots.

## Composition

```text
data_list
└─ data_list_item
```

## Accessibility

With `navigate` or `patch` the title is a link; the open row is marked with `current`.

## Data list or data table

Use a `data_list` for records read one by one, and a `data_table` to compare columns.
