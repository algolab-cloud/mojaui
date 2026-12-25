# AI tools

Coding assistants do well with MojaUI for a simple reason: the components are in your repository, where the tool can read them. A few lines make it better still.

## Tell it the rules

Put this in the file your tool reads, such as `AGENTS.md` or `CLAUDE.md`, and change the names:

```text
## User interface

- Use the MojaUI components in lib/my_app_web/components/ui. Read the
  @moduledoc of a component before you use it: it has a sample and the keys.
- See what exists with `mix moja_ui.list`, and add with
  `mix moja_ui.add <name> --yes`. Never copy a component by hand.
- Do not edit a file in components/ui unless you are asked to. Pass `class`,
  or write a component of our own around it.
- Colours are tokens: bg-primary, text-muted-foreground, border-border. No
  bg-blue-500 and no hex values. New tokens go in assets/css/app.css.
- Sides are start and end: ms-4, ps-2, text-start. Not ml-4, pl-2, text-left.
- Every control in a form stands inside <.field>, which gives it the label
  and the error: <.field :let={c} field={@form[:email]} label="Email">
  <.input {c} type="email" /></.field>
- The parts of dialog, sheet, popover and tabs take `for` with the id of the
  whole: <.dialog_content for="confirm">.
- Never write a <ui-...> element.
- In tests, set a select or a date picker with MojaUI.Test.change_value/4,
  because form/3 does not see it.
- When you are done: mix compile --warnings-as-errors, mix moja_ui.lint,
  mix moja_ui.doctor, mix test.
```

The rule about `for` is worth having. Assistants know the React version of these components, where the parts find each other by themselves.

## Pages it can read

- `/llms.txt` lists every guide and component of this site with a line about each.
- Every page can be had as Markdown: add `.md` to its address, for instance `/docs/forms.md`.
- `/r/registry.json` has the components with their class, their size and what they need.

## Let the compiler help

Components declare their attributes, so `mix compile --warnings-as-errors` finds an attribute that does not exist, a value that is not allowed and a required one that is missing. This catches most of what an assistant makes up. Let it run the command itself.

`mix moja_ui.lint --format json` gives the design faults as data: one array with the file, the line, the rule and a message.

## Ask well

Name the components you want: "a `data_table` of invoices with a `toolbar` for the status, and the filters in the URL". Point to a screen in your app that is already right, and say "like this one".

Then look at the result as you would at anybody's: on a phone, in the dark, with the keyboard.
