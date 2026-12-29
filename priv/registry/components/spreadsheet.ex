defmodule MojaUI.Components.Spreadsheet do
  @moduledoc """
  A grid of cells to type, copy, paste, fill and undo in, as in a spreadsheet.

  The server owns every value. The cells are drawn from your rows and from the
  drafts in a `MojaUI.TableQuery`; a small hook moves between the cells, chooses a
  range and sends one event with all the cells that a person changed:

      <.spreadsheet id="stock" label="Stock" rows={@goods} query={@query}
        on_edit="edit" on_undo="undo" on_save="save" on_discard="discard">
        <:col label="Item" key="name" kind="text" width={200} />
        <:col label="In stock" key="stock" kind="number" />
        <:col :let={g} label="Status">{status(g)}</:col>
      </.spreadsheet>

      def handle_event("edit", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.edit(&1, params, fn id, column, text -> check(id, column, text) end))}

      def handle_event("undo", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.undo(&1, params, fn id, column, text -> check(id, column, text) end))}

  It is a grid, and so one stop for `Tab`: the arrow keys move inside it. For a table
  that is read first and changed now and then, take `data_table` with `editable`.

  ## Cells

  A column with a `kind` can be changed: `text`, `number`, `select` with `options`, or
  `switch`. Without one it is only read, and a paste goes past it. The check that you
  give to `MojaUI.TableQuery.edit/3` may refuse single cells of a paste: each keeps
  its text, is marked, and its message stands under the grid. `:col` may draw the
  cell itself; without content it shows the value.

  ## Copy and paste

  A range is copied as text with tabs, which every spreadsheet reads, and pasted
  from it. One copied value fills the whole range. What does not fit in the grid is
  left out, and a screen reader hears how many cells were pasted. The values are
  copied as they are stored, not as `:col` draws them.

  ## Undo

  `Undo` goes back one step, a typed cell or a whole paste, and asks the same check
  again. The steps are in the query, so they hold over a reconnect of the page only if
  you keep the query. A save does not end them.

  ## Touch

  A tap chooses a cell and a second tap opens it. A range, copy and fill need a
  keyboard: a drag with a finger scrolls the grid.

  ## Keyboard

  Pattern: Grid

  | Key | Action |
  |---|---|
  | `Tab` | Moves into the grid and out of it. While typing, keeps the value and goes to the next cell |
  | `ArrowUp`, `ArrowDown`, `ArrowLeft`, `ArrowRight` | Move to the next cell; with `Shift` make the range larger; with `Control` go to the edge |
  | `Home`, `End` | Move to the first or last cell of the row; with `Control` of the grid |
  | `PageUp`, `PageDown` | Move ten rows |
  | `Enter`, `F2` | Opens the cell for typing. While typing, `Enter` keeps the value and goes down |
  | A letter or a digit | Starts typing in place of the value |
  | `Escape` | Gives up what is being typed, or the range |
  | `Space` | Turns a switch |
  | `Delete`, `Backspace` | Clear the range |
  | `Control+A` | Chooses every cell |
  | `Control+C`, `Control+X`, `Control+V` | Copy, cut and paste the range |
  | `Control+D` | Fills the range down from its first row |
  | `Control+Z`, `Control+Y` | Undo and redo, also `Control+Shift+Z` |

  On a Mac, `Command` is `Control`.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  alias MojaUI.TableQuery

  @moja_ui_name "spreadsheet"

  attr :id, :string, required: true
  attr :label, :string, required: true, doc: "The accessible name of the grid."
  attr :rows, :list, required: true, doc: "The rows, in the order in which they show."
  attr :query, :any, required: true, doc: "The `MojaUI.TableQuery` that holds what is not saved."

  attr :row_key, :any,
    default: nil,
    doc: "A function from a row to its unique key. Defaults to the row's `id`."

  attr :on_edit, :any, required: true, doc: "Event name or `%JS{}`. Sends `cells`, a list."
  attr :on_undo, :any, default: nil, doc: "Event name or `%JS{}`. Sends `way`: `undo` or `redo`."
  attr :on_save, :any, default: nil, doc: "Event name or `%JS{}` of \"Save\"."
  attr :on_discard, :any, default: nil, doc: "Event name or `%JS{}` of \"Discard\"."
  attr :target, :any, default: nil, doc: "`phx-target` for every event."

  attr :scroll_class, :any,
    default: "max-h-96",
    doc: "The height of the box in which the rows scroll, under a heading that stays."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :col, required: true, doc: "A column. `:let` gives the row with what was typed in it." do
    attr :label, :string, required: true
    attr :key, :string, doc: "The name of the value in the row. Needed with `kind`."
    attr :kind, :string, values: ~w(text number select switch), doc: "Makes the cells editable."
    attr :options, :list, doc: "The choices of a `select`, as text."
    attr :width, :integer, doc: "In px. Defaults to 128."
    attr :align, :string, values: ~w(start end)
  end

  def spreadsheet(assigns) do
    if Enum.any?(assigns.col, &(&1[:kind] && !&1[:key])),
      do: raise(ArgumentError, "<.spreadsheet> a column with a `kind` needs a `key`")

    query = assigns.query
    row_key = assigns.row_key || (& &1.id)

    rows =
      for {row, r} <- Enum.with_index(assigns.rows) do
        key = to_string(row_key.(row))
        drafts = Map.get(query.drafts, key, %{})

        shown =
          Enum.reduce(drafts, row, fn {column, value}, row ->
            TableQuery.put_value(row, column, value)
          end)

        %{key: key, row: shown, saved: row, r: r, drafts: drafts}
      end

    refused =
      for %{key: key, r: r} <- rows,
          col <- assigns.col,
          {_text, message} <- [query.refused[{key, col[:key]}]],
          do: %{r: r, label: col.label, message: message}

    unsaved =
      (Map.keys(query.drafts) ++ for({{id, _}, _} <- query.refused, do: id))
      |> Enum.uniq()
      |> length()

    assigns = assign(assigns, lines: rows, refused: refused, unsaved: unsaved)

    ~H"""
    <div
      id={@id}
      phx-hook=".Spreadsheet"
      data-slot="spreadsheet"
      data-edit={encode(@on_edit, @target)}
      data-undo={encode(@on_undo, @target)}
      data-text-sum={dgettext("moja_ui", "Cells: {cells} · Sum: {sum} · Average: {average}")}
      data-text-count={dgettext("moja_ui", "Cells: {cells}")}
      data-text-copied={dgettext("moja_ui", "Cells copied: {cells}")}
      data-text-pasted={dgettext("moja_ui", "Cells pasted: {cells} of {all}")}
      class={cn(["flex w-full min-w-0 flex-col gap-2", @class])}
      {@rest}
    >
      <div class={cn(["relative overflow-auto rounded-md border", @scroll_class])} data-box>
        <table
          role="grid"
          aria-label={@label}
          aria-multiselectable="true"
          class="w-max min-w-full table-fixed border-separate border-spacing-0 text-sm select-none"
        >
          <thead role="rowgroup">
            <tr role="row">
              <th
                role="columnheader"
                scope="col"
                class="sticky start-0 top-0 z-20 w-12 border-e border-b bg-muted"
              >
                <span class="sr-only">{dgettext("moja_ui", "Row")}</span>
              </th>
              <th
                :for={col <- @col}
                role="columnheader"
                scope="col"
                style={"width:#{col[:width] || 128}px"}
                class={[
                  "sticky top-0 z-10 h-8 truncate border-b bg-muted px-2 font-medium not-last:border-e",
                  if(numeric?(col), do: "text-end", else: "text-start")
                ]}
              >
                {col.label}
              </th>
            </tr>
          </thead>
          <tbody role="rowgroup">
            <tr :for={line <- @lines} :key={line.key} role="row">
              <th
                role="rowheader"
                scope="row"
                class="sticky start-0 z-10 h-8 border-e border-b bg-muted px-2 text-center text-xs font-normal text-muted-foreground tabular-nums in-[tr:last-child]:border-b-0"
              >
                {line.r + 1}
              </th>
              <.sheet_cell
                :for={{col, c} <- Enum.with_index(@col)}
                id={"#{@id}-#{line.r}-#{c}"}
                col={col}
                c={c}
                line={line}
                refused={@query.refused[{line.key, col[:key]}]}
              />
            </tr>
          </tbody>
        </table>
        <%!-- One field for every cell. The server never draws it, so no patch can touch what is typed. --%>
        <div id={"#{@id}-editor"} phx-update="ignore" data-editor hidden class="absolute z-10"></div>
      </div>
      <div class="flex min-h-8 flex-wrap items-center gap-2 text-sm">
        <p
          id={"#{@id}-sum"}
          phx-update="ignore"
          data-sum
          class="me-auto text-muted-foreground tabular-nums"
        >
        </p>
        <.button
          :for={{way, icon, label} <- ways()}
          :if={@on_undo}
          id={"#{@id}-#{way}"}
          variant="ghost"
          size="icon-sm"
          label={label}
          aria-disabled={!possible?(@query, way) && "true"}
          phx-click={possible?(@query, way) && @on_undo}
          phx-target={@target}
          phx-value-way={way}
        >
          <.icon name={icon} class={way == "redo" && "-scale-x-100"} />
        </.button>
        <span :if={@unsaved > 0} class="font-medium tabular-nums">
          {dngettext("moja_ui", "1 row not saved", "%{count} rows not saved", @unsaved,
            count: @unsaved
          )}
        </span>
        <.button
          :if={@on_discard && @unsaved > 0}
          id={"#{@id}-discard"}
          variant="ghost"
          size="sm"
          phx-click={@on_discard}
          phx-target={@target}
        >
          {dgettext("moja_ui", "Discard")}
        </.button>
        <.button
          :if={@on_save && @unsaved > 0}
          id={"#{@id}-save"}
          size="sm"
          aria-disabled={@refused != [] && "true"}
          phx-click={@refused == [] && @on_save}
          phx-target={@target}
        >
          {dgettext("moja_ui", "Save")}
        </.button>
      </div>
      <ul :if={@refused != []} role="alert" class="grid gap-1 text-sm text-destructive">
        <li :for={one <- Enum.take(@refused, 5)}>
          {dgettext("moja_ui", "%{column}, row %{row}: %{message}",
            column: one.label,
            row: one.r + 1,
            message: one.message
          )}
        </li>
        <li :if={length(@refused) > 5}>
          {dgettext("moja_ui", "And %{count} more", count: length(@refused) - 5)}
        </li>
      </ul>
      <p id={"#{@id}-live"} role="status" phx-update="ignore" class="sr-only"></p>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Spreadsheet">
      // Where the person is, which cells they chose and what they are typing live here.
      // Every value is the server's: a change is one event with its cells, and what a cell
      // shows is always the last rendering.
      const split = (text) => {
        // Tabs and lines, with quotes round a cell that holds one of them.
        const rows = [[]];
        let cell = "";
        let quoted = false;
        const clean = text.replace(/\r\n?/g, "\n").replace(/\n$/, "");
        for (let i = 0; i < clean.length; i++) {
          const ch = clean[i];
          if (quoted) {
            if (ch !== '"') cell += ch;
            else if (clean[i + 1] === '"') cell += clean[++i];
            else quoted = false;
          } else if (ch === '"' && cell === "") quoted = true;
          else if (ch === "\t" || ch === "\n") {
            rows.at(-1).push(cell);
            cell = "";
            if (ch === "\n") rows.push([]);
          } else cell += ch;
        }
        rows.at(-1).push(cell);
        return rows;
      };
      const quote = (text) => (/[\t\n"]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text);

      export default {
        mounted() {
          this.at = { r: 0, c: 0 };
          this.from = this.at;
          this.editing = null;
          this.off = [];
          const on = (type, handler, target = this.el) => {
            target.addEventListener(type, handler);
            this.off.push(() => target.removeEventListener(type, handler));
          };
          on("keydown", (e) => this.onKeydown(e));
          on("pointerdown", (e) => this.onPointerdown(e));
          on("pointermove", (e) => {
            if (!this.drag) return;
            const cell = document.elementFromPoint(e.clientX, e.clientY)?.closest("[role=gridcell]");
            if (cell && this.el.contains(cell)) this.move(this.place(cell), true);
          });
          on("pointerup", () => (this.drag = false), document);
          on("pointercancel", () => (this.drag = false), document);
          on("dblclick", (e) => {
            if (e.target.closest("[role=gridcell]")) this.open();
          });
          on("focusin", (e) => {
            const cell = e.target.closest("[role=gridcell]");
            if (cell && !this.same(this.place(cell), this.at)) this.move(this.place(cell));
          });
          // Safari sends copy and paste to an element without selected text only when asked.
          for (const type of ["beforecopy", "beforecut", "beforepaste"]) {
            on(type, (e) => this.mine(e) && e.preventDefault());
          }
          on("copy", (e) => this.mine(e) && this.copy(e));
          on("cut", (e) => {
            if (!this.mine(e)) return;
            this.copy(e);
            this.clear();
          });
          on("paste", (e) => this.mine(e) && this.paste(e));
          this.paint();
        },

        updated() {
          this.paint();
        },

        destroyed() {
          this.off.forEach((off) => off());
        },

        mine(e) {
          return !this.editing && !!e.target.closest?.("[role=gridcell]");
        },

        // ---- where

        size() {
          const rows = this.el.querySelectorAll("tbody tr");
          const cells = rows[0]?.querySelectorAll("[role=gridcell]").length || 0;
          return { rows: rows.length, cols: cells };
        },

        cell({ r, c }) {
          return document.getElementById(`${this.el.id}-${r}-${c}`);
        },

        place(cell) {
          return { r: Number(cell.dataset.r), c: Number(cell.dataset.c) };
        },

        same(a, b) {
          return a.r === b.r && a.c === b.c;
        },

        hold({ r, c }) {
          const { rows, cols } = this.size();
          return {
            r: Math.max(0, Math.min(r, rows - 1)),
            c: Math.max(0, Math.min(c, cols - 1)),
          };
        },

        range() {
          return {
            top: Math.min(this.at.r, this.from.r),
            bottom: Math.max(this.at.r, this.from.r),
            start: Math.min(this.at.c, this.from.c),
            end: Math.max(this.at.c, this.from.c),
          };
        },

        // The cells of the range, row by row.
        chosen() {
          const { top, bottom, start, end } = this.range();
          const rows = [];
          for (let r = top; r <= bottom; r++) {
            const row = [];
            for (let c = start; c <= end; c++) row.push(this.cell({ r, c }));
            rows.push(row);
          }
          return rows;
        },

        move(to, extend = false) {
          this.at = this.hold(to);
          if (!extend) this.from = this.at;
          this.paint();
          const cell = this.cell(this.at);
          cell?.focus({ preventScroll: true });
          this.show(cell);
        },

        // Into view, past the heading and the row numbers that stay in place.
        show(cell) {
          const box = this.el.querySelector("[data-box]");
          const head = this.el.querySelector("thead th");
          if (!cell || !head) return;
          const a = cell.getBoundingClientRect();
          const b = box.getBoundingClientRect();
          const rtl = this.rtl();
          const left = b.left + (rtl ? 0 : head.offsetWidth);
          const right = b.right - (rtl ? head.offsetWidth : 0);
          if (a.top < b.top + head.offsetHeight) box.scrollTop -= b.top + head.offsetHeight - a.top;
          else if (a.bottom > b.bottom) box.scrollTop += a.bottom - b.top - box.clientHeight;
          if (a.left < left) box.scrollLeft -= left - a.left;
          else if (a.right > right) box.scrollLeft += a.right - right;
          cell.scrollIntoView({ block: "nearest", inline: "nearest" });
        },

        rtl() {
          return getComputedStyle(this.el).direction === "rtl";
        },

        paint() {
          const { rows } = this.size();
          if (rows === 0) return;
          this.at = this.hold(this.at);
          this.from = this.hold(this.from);
          const { top, bottom, start, end } = this.range();
          for (const cell of this.el.querySelectorAll("[role=gridcell]")) {
            const { r, c } = this.place(cell);
            const on = r >= top && r <= bottom && c >= start && c <= end;
            cell.setAttribute("aria-selected", String(on));
            cell.tabIndex = this.same({ r, c }, this.at) ? 0 : -1;
          }
          this.sum();
        },

        sum() {
          const cells = this.chosen().flat();
          const line = this.el.querySelector("[data-sum]");
          const numbers = cells
            .map((cell) => cell.dataset.text.trim())
            .filter((text) => text !== "" && Number.isFinite(Number(text)))
            .map(Number);
          const { textSum, textCount } = this.el.dataset;
          if (cells.length < 2) line.textContent = "";
          else if (numbers.length === 0) line.textContent = this.fill(textCount, { cells: cells.length });
          else {
            const sum = numbers.reduce((a, b) => a + b, 0);
            const write = (n) => n.toLocaleString("en", { maximumFractionDigits: 2 });
            line.textContent = this.fill(textSum, {
              cells: cells.length,
              sum: write(sum),
              average: write(sum / numbers.length),
            });
          }
        },

        fill(text, values) {
          return text.replace(/\{(\w+)\}/g, (_, name) => values[name]);
        },

        say(text) {
          document.getElementById(`${this.el.id}-live`).textContent = text;
        },

        // ---- keys and the pointer

        onPointerdown(e) {
          const cell = e.target.closest("[role=gridcell]");
          if (!cell || e.button !== 0) return;
          if (this.editing) this.close(true);
          const to = this.place(cell);
          const again = this.same(to, this.at) && document.activeElement === cell;
          if (e.pointerType === "touch") {
            // a second tap opens the cell; a finger that moves scrolls
            cell.addEventListener("click", () => (again ? this.open() : this.move(to)), {
              once: true,
            });
            return;
          }
          e.preventDefault();
          this.drag = true;
          this.move(to, e.shiftKey);
        },

        onKeydown(e) {
          if (this.editing) return this.editKey(e);
          if (!this.mine(e) || e.altKey) return;
          const command = e.ctrlKey || e.metaKey;
          const { r, c } = this.at;
          const { rows, cols } = this.size();
          const side = this.rtl() ? -1 : 1;
          const go = {
            ArrowUp: () => ({ r: command ? 0 : r - 1, c }),
            ArrowDown: () => ({ r: command ? rows - 1 : r + 1, c }),
            ArrowLeft: () => ({ r, c: command ? (side > 0 ? 0 : cols - 1) : c - side }),
            ArrowRight: () => ({ r, c: command ? (side > 0 ? cols - 1 : 0) : c + side }),
            Home: () => ({ r: command ? 0 : r, c: 0 }),
            End: () => ({ r: command ? rows - 1 : r, c: cols - 1 }),
            PageUp: () => ({ r: r - 10, c }),
            PageDown: () => ({ r: r + 10, c }),
          }[e.key];
          const key = e.key.toLowerCase();
          if (go) this.move(go(), e.shiftKey);
          else if (command && key === "a") {
            this.from = { r: 0, c: 0 };
            this.move({ r: rows - 1, c: cols - 1 }, true);
          } else if (command && key === "d") this.fillDown();
          else if (command && key === "z") this.undo(e.shiftKey ? "redo" : "undo");
          else if (command && key === "y") this.undo("redo");
          else if (command) return; // copy, cut and paste come as events of their own
          else if (e.key === "Enter" || e.key === "F2") this.open();
          else if (e.key === "Delete" || e.key === "Backspace") this.clear();
          else if (e.key === "Escape") this.move(this.at);
          else if (e.key === " " && this.cell(this.at).dataset.kind === "switch") this.turn();
          else if (e.key.length === 1) {
            if (!this.open(e.key)) return;
          } else return;
          e.preventDefault();
        },

        // ---- typing

        turn() {
          const cell = this.cell(this.at);
          this.send([[cell, cell.dataset.text === "true" ? "false" : "true"]]);
        },

        open(typed) {
          const cell = this.cell(this.at);
          const kind = cell?.dataset.kind;
          if (!kind) return false;
          if (kind === "switch") {
            if (typed === undefined) this.turn();
            return true;
          }
          const box = this.el.querySelector("[data-editor]");
          let field;
          if (kind === "select") {
            field = document.createElement("select");
            for (const option of JSON.parse(cell.dataset.options || "[]")) {
              field.add(new Option(option, option));
            }
            field.value = cell.dataset.text;
          } else {
            field = document.createElement("input");
            field.type = "text";
            field.autocomplete = "off";
            if (kind === "number") field.inputMode = "decimal";
            field.value = typed ?? cell.dataset.text;
          }
          field.className =
            "h-full w-full rounded-none bg-background px-2 text-sm text-foreground outline-none ring-2 ring-inset ring-ring";
          const heads = this.el.querySelectorAll("thead th");
          const row = cell.closest("tr").querySelector("th").textContent.trim();
          field.setAttribute("aria-label", `${heads[this.at.c + 1].textContent.trim()} ${row}`);
          box.replaceChildren(field);
          box.hidden = false;
          Object.assign(box.style, {
            top: `${cell.offsetTop}px`,
            left: `${cell.offsetLeft}px`,
            width: `${cell.offsetWidth}px`,
            height: `${cell.offsetHeight}px`,
          });
          // The row, not the place: rows may change under the field while it is typed in.
          this.editing = { field, id: cell.dataset.id, column: cell.dataset.column };
          field.addEventListener("blur", () => {
            if (this.editing?.field === field && document.hasFocus()) this.close(true, false);
          });
          field.focus();
          if (typed === undefined) field.select?.();
          return true;
        },

        close(keep, focus = true) {
          const { field, id, column } = this.editing;
          this.editing = null;
          const cell = [...this.el.querySelectorAll("[role=gridcell]")].find(
            (one) => one.dataset.id === id && one.dataset.column === column,
          );
          const value = field.value;
          const box = this.el.querySelector("[data-editor]");
          if (focus) this.cell(this.at)?.focus({ preventScroll: true });
          box.hidden = true;
          box.replaceChildren();
          if (keep && cell) this.send([[cell, value]]);
        },

        editKey(e) {
          if (e.isComposing) return;
          const { r, c } = this.at;
          if (e.key === "Escape") this.close(false);
          else if (e.key === "Enter") {
            this.close(true);
            this.move({ r: r + 1, c });
          } else if (e.key === "Tab") {
            this.close(true);
            this.move({ r, c: c + (e.shiftKey ? -1 : 1) });
          } else return;
          e.preventDefault();
          e.stopPropagation();
        },

        // ---- many cells

        // Pairs of a cell and its new text. A read-only cell and one that does not change
        // are left out, and the server gets the rest in one event.
        send(pairs) {
          const cells = pairs
            .filter(([cell, value]) => cell?.dataset.kind && cell.dataset.text !== value)
            .map(([cell, value]) => {
              const { id, column, was, text } = cell.dataset;
              return { id, column, was, value, before: text };
            });
          if (cells.length > 0) this.push(this.el.dataset.edit, { cells });
        },

        push(encoded, payload) {
          if (!encoded) return;
          const ops = JSON.parse(encoded).map(([op, args]) =>
            op === "push"
              ? [op, { ...args, value: { ...(args.value || {}), ...payload } }]
              : [op, args],
          );
          this.liveSocket.execJS(this.el, JSON.stringify(ops));
        },

        undo(way) {
          this.push(this.el.dataset.undo, { way });
        },

        clear() {
          const empty = (cell) => (cell.dataset.kind === "switch" ? "false" : "");
          this.send(
            this.chosen()
              .flat()
              .filter((cell) => cell.dataset.kind !== "select")
              .map((cell) => [cell, empty(cell)]),
          );
        },

        fillDown() {
          const [first, ...rest] = this.chosen();
          this.send(rest.flatMap((row) => row.map((cell, i) => [cell, first[i].dataset.text])));
        },

        copy(e) {
          e.preventDefault();
          const rows = this.chosen();
          const text = rows
            .map((row) => row.map((cell) => quote(this.copied(cell))).join("\t"))
            .join("\n");
          e.clipboardData.setData("text/plain", text);
          this.say(this.fill(this.el.dataset.textCopied, { cells: rows.flat().length }));
        },

        // A cell that is only read may have no value of its own: then what it shows.
        copied(cell) {
          return cell.dataset.column ? cell.dataset.text : cell.textContent.trim().replace(/\s+/g, " ");
        },

        paste(e) {
          e.preventDefault();
          const rows = split(e.clipboardData.getData("text/plain"));
          const { top, start, bottom, end } = this.range();
          const one = rows.length === 1 && rows[0].length === 1;
          const high = one ? bottom - top + 1 : rows.length;
          const wide = one ? end - start + 1 : Math.max(...rows.map((row) => row.length));
          const pairs = [];
          let all = 0;
          for (let r = 0; r < high; r++) {
            for (let c = 0; c < wide; c++) {
              const value = one ? rows[0][0] : rows[r][c];
              if (value === undefined) continue;
              all++;
              const cell = this.cell({ r: top + r, c: start + c });
              if (cell?.dataset.kind) pairs.push([cell, value.trim()]);
            }
          }
          this.send(pairs);
          this.from = this.hold({ r: top, c: start });
          this.move({ r: top + high - 1, c: start + wide - 1 }, true);
          this.say(this.fill(this.el.dataset.textPasted, { cells: pairs.length, all }));
        },
      };
    </script>
    """
  end

  attr :id, :string, required: true
  attr :col, :map, required: true
  attr :c, :integer, required: true
  attr :line, :map, required: true
  attr :refused, :any, required: true

  defp sheet_cell(%{col: col, line: line} = assigns) do
    was = if col[:key], do: line.saved |> TableQuery.value(col.key) |> to_string(), else: ""

    text =
      case assigns.refused do
        {text, _message} -> text
        nil -> if col[:key], do: line.row |> TableQuery.value(col.key) |> to_string(), else: ""
      end

    assigns =
      assign(assigns,
        was: was,
        text: text,
        message: assigns.refused && elem(assigns.refused, 1),
        draft: is_map_key(line.drafts, col[:key])
      )

    ~H"""
    <td
      id={@id}
      role="gridcell"
      tabindex={if @line.r == 0 and @c == 0, do: "0", else: "-1"}
      aria-readonly={!@col[:kind] && "true"}
      aria-invalid={@message && "true"}
      data-r={@line.r}
      data-c={@c}
      data-id={@line.key}
      data-column={@col[:key]}
      data-kind={@col[:kind]}
      data-options={@col[:options] && Phoenix.json_library().encode!(@col.options)}
      data-text={@text}
      data-was={@was}
      class={[
        "relative h-8 truncate border-b px-2 not-last:border-e in-[tr:last-child]:border-b-0",
        "focus-visible:outline-2 focus-visible:-outline-offset-2 aria-selected:bg-primary/10",
        "aria-invalid:bg-destructive/10 aria-invalid:text-destructive",
        numeric?(@col) && "text-end tabular-nums",
        !@col[:kind] && "text-muted-foreground aria-selected:text-foreground"
      ]}
    >
      <span :if={@draft} class="absolute start-0 top-0 inline-flex p-0.5">
        <span aria-hidden="true" class="size-1.5 rounded-full bg-warning"></span>
        <span class="sr-only">{dgettext("moja_ui", "Not saved")}</span>
      </span>
      <%= cond do %>
        <% @message != nil -> %>
          {@text}
        <% @col[:kind] == "switch" -> %>
          <.icon :if={@text == "true"} name="check" class="mx-auto" />
          <span class="sr-only">
            {if @text == "true", do: dgettext("moja_ui", "Yes"), else: dgettext("moja_ui", "No")}
          </span>
        <% @col.inner_block != nil -> %>
          {render_slot(@col, @line.row)}
        <% true -> %>
          {@text}
      <% end %>
    </td>
    """
  end

  defp ways do
    [
      {"undo", "rotate-ccw", dgettext("moja_ui", "Undo")},
      {"redo", "rotate-ccw", dgettext("moja_ui", "Redo")}
    ]
  end

  defp possible?(query, "undo"), do: query.done != []
  defp possible?(query, "redo"), do: query.undone != []

  defp numeric?(col), do: col[:align] == "end" or (col[:align] == nil and col[:kind] == "number")

  defp encode(nil, _target), do: nil
  defp encode(%JS{ops: ops}, _target), do: Phoenix.json_library().encode!(ops)
  defp encode(event, nil), do: encode(JS.push(event), nil)
  defp encode(event, target), do: encode(JS.push(event, target: target), nil)
end
