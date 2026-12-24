## Usage

`value` says which step the person is on. The server owns it.

```heex
<.stepper label="New order" value="address">
  <:step value="items" label="Items" />
  <:step value="address" label="Address" />
  <:step value="pay" label="Payment" />
</.stepper>
```

## Composition

```text
stepper
└── step (value, label, description, optional, error, done, navigate, patch, href)
```

## Stepper, progress or tabs

A stepper shows the order of a task. `progress/1` shows an amount. `tabs/1` has no order.
