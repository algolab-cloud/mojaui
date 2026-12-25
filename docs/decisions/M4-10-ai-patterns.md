# M4-10: pieces for AI chat are patterns, and one new component

Written on 25 Dec 2026. Compared with the 21 pages of shadcn's "AI Elements" on that day.

## Decision

shadcn's AI Elements are not components either: each page is a composition of components with code
to copy. Ours are the same. A **pattern** is a registry entry with `"docs_only": true` and
`"group": "ai"`: a page with live examples, their code, the command that adds the parts it is made
of, and nothing of its own to install or to keep up to date.

One new component is made, `prompt_input`, because its behaviour cannot be put together from
markup: Enter sends and Shift+Enter does not, text being composed (IME) is never sent, Enter is a
new line on a touch keyboard, the draft survives a patch, a reconnect and a failed send, and the
send button turns into a stop button without losing the focus.

| Theirs | Ours | Why |
|---|---|---|
| Chain of thought | pattern on `trace` | A step that holds steps is a nested `trace` |
| Chat | pattern on `message_scroller`, `message`, `bubble`, `prompt_input` | The scroller already follows the end and keeps the place |
| Checkpoint | pattern on `marker`, `button` | A separator with a button in it |
| Confirmation | pattern on `item`, `button`, `trace` | The question is a row; the answer becomes a step |
| Context | pattern on `popover`, `progress` | A popover, not a hover card: it also opens by touch and by key |
| File tree | pattern on `tree`, `code_block` | `tree` has the keys and the choice |
| Inline citation | pattern on `hover_card`, `badge` | The trigger stays a link, so nothing is lost without hover |
| Message | the component we have, `message` | Same parts, and an example of actions under an answer |
| Model selector | pattern on `dropdown_menu`, `dropdown_menu_extras` | A menu with one choice |
| Plan | pattern on `trace` | Steps that wait, run and are done |
| Prompt input | **new component** `prompt_input` | See above |
| Queue | pattern on `trace`, `button` | Two foldable lists |
| Reasoning | pattern on `collapsible` | The server opens it while text comes and closes it after |
| Sources | pattern on `trace` | One step that holds links |
| Stack trace | pattern on `trace`, `code_block` | A failed step that holds its frames |
| Subagent | pattern on `trace`, `badge` | A step that holds the steps of another assistant |
| Suggestion | pattern on `button`, `prompt_input` | Buttons that send a text |
| Task | pattern on `trace` | Steps with files in them |
| Terminal | pattern on `trace`, `code_block` | Output is text in a code block |
| Test results | pattern on `trace`, `code_block` | Suites hold tests, tests hold their failure |
| Tool | pattern on `trace`, `code_block` | A step with what went in and what came out |

## Small additions to components

- `trace_step`: `icon`, drawn in place of the status icon except while it runs (the word for
  the status is still spoken), and the status `skipped`, for what was refused or left out.
- `message_scroller_content`: `announce={false}`. A log that speaks every addition reads an answer
  out piece by piece as it comes. With it off, the page says the two things that matter in
  a `role="status"` of its own: that the assistant is answering, and that the answer is ready.
- `icon`: twelve more names, those that the patterns and the stop button draw.

## Text that streams in

No component and no script. A list with `:key` (LiveView 1.1 and later) sends only the entry
that changed, and an answer split into paragraphs is a keyed list too, so a new word sends the last
paragraph and never the page. An entry must use only its own values: one that also reads what changes
with each word is sent again with it, and so is a value worked out in `render`. A LiveView `stream` would send the whole turn each time, and its
items cannot be read back when the page reconnects.

The answer must not live in the LiveView: that process ends with the connection. A process of its
own writes it; the page reads what there is and then listens. `/examples/chat` works so, and
the guide "AI chat" shows the code.

## Check it again

1. `cd e2e && npx playwright test tests/prompt_input.spec.ts tests/ai.spec.ts`: the keys, the draft
   through a lost connection, the stop button, and the size of the messages while an answer grows.
2. In `docs/lib/moja_ui_docs_web/live/showcase_chat.ex` let an entry of the list read `@chat.state`, or
   work out `turns` in `render`: each word then sends 4 to 11 KB instead of about 1 KB, and the test
   that reads the messages fails.
