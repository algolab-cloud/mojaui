## Usage

```heex
<.alert>
  <:icon><.icon name="info" /></:icon>
  <.alert_title>Heads up</.alert_title>
  <.alert_description>Your changes are saved.</.alert_description>
</.alert>
```

## Composition

```text
alert
├─ :icon
├─ alert_title
└─ alert_description
```

There is no action part: place a button with `class="absolute end-3 top-3"` and give the alert `relative pe-28`.

## Accessibility

The default alert has `role="status"` and a destructive one `role="alert"`, which a screen reader reads at once. Keep colour from carrying the meaning alone: say it in the title.

## Alert or toast

An `alert` stays on the page next to what it is about. A toast (`sonner`) reports something that just happened and goes away.
