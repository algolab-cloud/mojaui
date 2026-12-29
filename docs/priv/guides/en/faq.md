# Questions and answers

## Is it ready for use?

Not yet. Nothing is published on Hex, and names may change before the first release. The components are tested, but plan for changes.

## What does it cost?

Nothing. The licence is MIT, for the library and for the copies in your app. UI SDK and the Lucide icons have their own open licences, which are listed in `THIRD_PARTY_NOTICES.md` in the package.

## Is it made by the people of shadcn/ui?

No. It follows the look and the names of shadcn/ui, and is written for LiveView. The two projects have no connection.

## Do I need Node?

No. Phoenix's own esbuild and Tailwind are enough. Only the optional chart library comes from npm.

## Can I use it beside daisyUI or CoreComponents?

Yes. Both can stay on one page with mojaui, which helps when you move an app over screen by screen. [Installation](/docs/installation) shows how to share the names.

## Can I use it without LiveView?

Yes, for pages made by a Phoenix controller. The components work in any HEEx template, and menus and dialogs open there too. What needs a LiveView is everything that talks to the server while the page stays: `on_change`, sorting a table, toasts from the server.

## May I edit the files?

Yes, that is the idea. The installer sees your edits and never overwrites them without `--force`. See [Updating](/docs/updating).

## How do I remove a component?

Delete its file, its `import` in `ui.ex` and its entry in `moja_ui.json`. If it was a widget, delete its line in `assets/js/moja_ui.js` as well. `mix moja_ui.doctor` tells you if something still points to it.

## The build says it could not resolve "moja_ui/dialog"

esbuild looks for packages in `deps/`. With a path dependency, make a link: `ln -s ../../moja_ui deps/moja_ui`. With a dependency from Hex or Git, run `mix deps.get`.

## The page raises "the table identifier does not refer to an existing ETS table"

If the next lines name `TwMerge`, then `TwMerge.Cache` is not running. It belongs first in the `children` of your `application.ex`. `init` puts it there, and prints the line when it could not.

## A menu opens, but the server hears nothing

Check that `app.js` ends with `window.liveSocket = liveSocket`, and that the component has `on_change`, `on_select` or `on_open_change`.

## The options of my select do not change

They do when you pass them as `options`. Options written as `select_item` in the template are drawn once. Give the select another `id` when they change.

## The form does not send my select

A select needs a `name`, or a `field`. If nothing is chosen, it sends nothing, like a radio group. In a test, use `MojaUI.Test.change_value/4`, because `form/3` does not see it.

## Which icons are there?

`<.icon name="chevron-down" />` draws the Lucide icons the components use. A name that starts with `hero-` goes to the Heroicons of your Phoenix app. For any other, add its lines to your copy of `icon.ex`.

## Can I change the language of one component?

Many texts have an attribute, such as `close_label` of `dialog_content`. For all of them at once, see [Languages](/docs/languages).
