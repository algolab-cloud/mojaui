// The error state of a control whose inside LiveView leaves alone
// (`phx-update="ignore"`): select and combobox.
//
// The server writes it on the wrapper, as data-moja-invalid ("true" or
// "false") and data-moja-describedby (ids, or ""). This file copies both to the
// button's aria-invalid and aria-describedby. Mounting the control again for an
// error would close its list and drop the focus the person has on its button.
export const ARIA_WATCHED = ["data-moja-invalid", "data-moja-describedby"];

export function syncTriggerAria(root, button) {
  if (!button) return;
  if (root.getAttribute("data-moja-invalid") === "true")
    button.setAttribute("aria-invalid", "true");
  else button.removeAttribute("aria-invalid");
  const ids = root.getAttribute("data-moja-describedby");
  if (ids) button.setAttribute("aria-describedby", ids);
  else button.removeAttribute("aria-describedby");
}
