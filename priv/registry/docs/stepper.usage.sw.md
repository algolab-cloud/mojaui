## Matumizi

`value` inasema mtu yuko hatua gani. Seva inaimiliki.

```heex
<.stepper label="Oda mpya" value="address">
  <:step value="items" label="Bidhaa" />
  <:step value="address" label="Anwani" />
  <:step value="pay" label="Malipo" />
</.stepper>
```

## Muundo

```text
stepper
└── step (value, label, description, optional, error, done, navigate, patch, href)
```

## Stepper, progress au tabs

Stepper inaonyesha mpangilio wa kazi. `progress/1` inaonyesha kiasi. `tabs/1` haina mpangilio.
