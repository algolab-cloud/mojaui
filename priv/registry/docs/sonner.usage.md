## Usage

Put one `toaster/1` in your layout, then push toasts from the server.

```heex
<.toaster id="toaster" flash={%{}} />
```

In an event handler: `MojaUI.Toast.push(socket, "Saved", variant: "success")`.

## What to say

A toast disappears. Use it to confirm something done, never for the only copy of an error the person must act on.
