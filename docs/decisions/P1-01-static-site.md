# P1-01: the whole site as files

Card pages/static. Written on 26 Dec 2026.

## The question

GitHub Pages serves files. mojaui's site is a LiveView app: 243 of its 857 examples have code on
the server, and so have the search, the theme builder, the blocks and the example pages. On the
static site all of them must work, and a change to a component, an example or a guide must not
need a second change anywhere.

## What was tried and weighed

| Way | Why not |
|---|---|
| Record the server's answers to every press | An example has endless states: typed text, order of presses, time. A press that was not recorded is dead |
| Write the behaviour of each example again in JavaScript | 243 second copies, and each change made twice |
| Run Erlang itself in the page (WebAssembly) | Several megabytes before the first press, on every example frame |
| **Compile the site's own Elixir code to JavaScript** | **Chosen** |

## How it works

`mix moja_ui.docs.export` asks the docs app's own endpoint for every page, follows each link, and
writes what it answers. Then it looks at what each page is made of:

- A page with nothing that changes on a server is its HTML. LiveView's client gets the page's own
  HTML as the answer, so hooks and `JS` commands work.
- A live component that handles events, ticks, reads the address or the clock is **alive**: its
  compiled module (the Core Erlang in the beam file) is written as JavaScript, with everything it
  reaches, and it runs in the place where it stood.
- A LiveView that handles events itself (theme builder, charts, colours, example pages) runs whole.

LiveView's client is the real one. It gets a transport that stays in the page, and behind that is
the real `Phoenix.LiveView.Channel`, compiled too: the same diffs as from a server. Uploads,
`send_update_after`, streams, flash messages and a pretend assistant's process need no special case.

| Part | Where |
|---|---|
| Asks for the pages, finds what is alive, writes the files | `docs/lib/moja_ui_docs/static/export.ex` |
| Addresses under the base path, one for each language | `static/address.ex` |
| Core Erlang to JavaScript, and what is reached from where | `static/compiler.ex`, `emit.ex`, `bundle.ex` |
| What stands for the server: session, routes, the page's frame | `static/browser.ex`, `page.ex`, `runtime.ex` |
| Erlang's terms, built-in functions, processes, the transport | `docs/assets/static/*.js` |

None of these files names a component, an example or a guide.

## One source

After any change run one command:

    bash scripts/pages-release.sh

When code asks for something that no browser has (a file, a database, a function of Erlang that the
runtime lacks), the export **stops** and names the file, the line and the call. It also stops at a dead
link or anchor, and at an event in an example that nothing answers. Then either the example changes, or
`docs/assets/static/natives.js` gets the missing function, for every example at once.

## Proof

`scripts/pages-check.sh`. Every page is opened in two browsers. Every example is pressed, typed into and
chosen from on the live app and on the files at the same time, and the text, states and aria attributes
have to be the same after each step. The browser tests of the docs app run on the files as well: the
fixture turns `/components/button?locale=sw` into `/mojaui/sw/components/button/`.
`docs/test/static/static_test.exs` compares the codes and CSS of about 300 themes.

## What differs from the live site

- Every page is a file, so going to another page loads it. A page's address ends in `/`, and
  Kiswahili has addresses of its own (`/sw/…`) in place of `?locale=sw`.
- A theme shows as `/themes/?preset=CODE`. `/themes/CODE` works too: `404.html` leads there.
- The conversation on `/examples/chat` ends when the page is loaded again. The live app keeps it for
  ten minutes.
- `/themes/?view=both`, opened directly, calls its first frame "Preview" and not "Preview, light" for a
  screen reader.
- An uploaded file goes nowhere. Its size is counted, and it is dropped.
