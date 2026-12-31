// What a text may hold and what the buttons of `rich_text` do, with Tiptap (MIT).
//
// The names here are those of `MojaUI.RichText`, which reads the document on the server and
// drops what it does not know. A new part goes into both.
import { Editor, Extension } from "@tiptap/core";
import { Highlight } from "@tiptap/extension-highlight";
import { Image } from "@tiptap/extension-image";
import { Mention } from "@tiptap/extension-mention";
import { TableKit } from "@tiptap/extension-table";
import { TaskItem } from "@tiptap/extension-task-item";
import { TaskList } from "@tiptap/extension-task-list";
import { TextAlign } from "@tiptap/extension-text-align";
import { CharacterCount, Placeholder } from "@tiptap/extensions";
import { PluginKey } from "@tiptap/pm/state";
import { StarterKit } from "@tiptap/starter-kit";
import { Suggestion } from "@tiptap/suggestion";

// The same addresses as `MojaUI.RichText` lets through. A path of this site has one `/`.
const good = (address, schemes) => {
  const text = String(address ?? "").trim();
  if (!text || /[\x00-\x20\x7f"<>\\]/.test(text) || text.startsWith("//"))
    return null;
  if (/^[/#]/.test(text)) return text;
  const scheme = /^([a-z][a-z0-9+.-]*):./i.exec(text)?.[1].toLowerCase();
  return schemes.includes(scheme) ? text : null;
};
export const linkAddress = (text) =>
  good(text, ["http", "https", "mailto", "tel"]);
export const imageAddress = (text) => good(text, ["http", "https"]);

// "example.org" is meant as an address, and "neema@example.org" as a letter.
export const asLink = (typed) => {
  const text = typed.trim();
  if (/^[^\s@/:]+@[^\s@/:]+\.[^\s@/:]+$/.test(text))
    return linkAddress(`mailto:${text}`);
  if (/^[^\s/:@]+\.[^\s/:@]{2,}(?:[/?#:]|$)/.test(text))
    return linkAddress(`https://${text}`);
  return linkAddress(text);
};

const align = (to) => ({
  run: (chain) => chain.setTextAlign(to),
  on: (editor) => editor.isActive({ textAlign: to }),
});
const heading = (level) => ({
  run: (chain) => chain.toggleHeading({ level }),
  on: (editor) => editor.isActive("heading", { level }),
});
const inTable = (name) => ({
  run: (chain) => chain[name](),
  can: (editor) => editor.can()[name](),
});

/** What each button does, and when it is pressed in or cannot be pressed. */
export const TOOLS = {
  undo: { run: (c) => c.undo(), can: (e) => e.can().undo() },
  redo: { run: (c) => c.redo(), can: (e) => e.can().redo() },
  paragraph: {
    run: (c) => c.setParagraph(),
    on: (e) => e.isActive("paragraph"),
  },
  h1: heading(1),
  h2: heading(2),
  h3: heading(3),
  bold: { run: (c) => c.toggleBold(), on: "bold" },
  italic: { run: (c) => c.toggleItalic(), on: "italic" },
  underline: { run: (c) => c.toggleUnderline(), on: "underline" },
  strike: { run: (c) => c.toggleStrike(), on: "strike" },
  code: { run: (c) => c.toggleCode(), on: "code" },
  highlight: { run: (c) => c.toggleHighlight(), on: "highlight" },
  link: { on: "link" },
  bullets: { run: (c) => c.toggleBulletList(), on: "bulletList" },
  numbers: { run: (c) => c.toggleOrderedList(), on: "orderedList" },
  tasks: { run: (c) => c.toggleTaskList(), on: "taskList" },
  quote: { run: (c) => c.toggleBlockquote(), on: "blockquote" },
  code_block: { run: (c) => c.toggleCodeBlock(), on: "codeBlock" },
  rule: { run: (c) => c.setHorizontalRule() },
  start: {
    run: (c) => c.unsetTextAlign(),
    on: (e) => !["center", "right"].some((to) => e.isActive({ textAlign: to })),
  },
  center: align("center"),
  end: align("right"),
  image: {},
  table: {
    run: (c) => c.insertTable({ rows: 3, cols: 3, withHeaderRow: true }),
    can: (e) => !e.isActive("table"),
    on: "table",
  },
  row_add: inTable("addRowAfter"),
  row_delete: inTable("deleteRow"),
  column_add: inTable("addColumnAfter"),
  column_delete: inTable("deleteColumn"),
  table_delete: inTable("deleteTable"),
};

// A list that opens while a person types: after `/` the parts, after `@` the people. The
// hook draws it; this says what was typed, where, and what a choice does.
const list = (name, char, startOfLine, open) => ({
  pluginKey: new PluginKey(name),
  char,
  startOfLine,
  allowSpaces: false,
  // The hook finds the entries, also those that come from the server.
  items: () => [],
  render: () => open(name),
});

/**
 * Puts an editor into `element`. `options`: `content` (a document), `editable`, `attributes`
 * of the field, `placeholder`, `limit`, `parts` (which nodes and marks a person may use),
 * `open(name)`, the renderer of the lists, `onChange`, `onState`, `onFiles`.
 */
export function createEditor(element, options) {
  const { parts, open } = options;
  const has = (...names) => names.some((name) => parts.includes(name));
  const levels = [1, 2, 3].filter((level) => has(`h${level}`));

  const extensions = [
    StarterKit.configure({
      heading: levels.length ? { levels } : false,
      bold: has("bold") && {},
      italic: has("italic") && {},
      underline: has("underline") && {},
      strike: has("strike") && {},
      code: has("code") && {},
      bulletList: has("bullets") && {},
      orderedList: has("numbers") && {},
      listItem: has("bullets", "numbers") && {},
      listKeymap: has("bullets", "numbers", "tasks") && {},
      blockquote: has("quote") && {},
      codeBlock: has("code_block") && {},
      horizontalRule: has("rule") && {},
      link: has("link") && {
        openOnClick: false,
        autolink: true,
        defaultProtocol: "https",
        isAllowedUri: (address) => asLink(address) !== null,
      },
    }),
    Placeholder.configure({ placeholder: options.placeholder ?? "" }),
    CharacterCount.configure({ limit: options.limit || null }),
    has("highlight") && Highlight,
    has("center", "end") &&
      TextAlign.configure({
        types: ["heading", "paragraph"],
        alignments: ["center", "right"],
      }),
    has("tasks") && TaskList,
    has("tasks") &&
      TaskItem.configure({
        nested: true,
        a11y: { checkboxLabel: () => options.taskLabel ?? "" },
      }),
    has("image") && Image.configure({ allowBase64: false }),
    has("table") && TableKit.configure({ table: { resizable: false } }),
    has("mention") &&
      Mention.configure({
        renderText: ({ node }) => `@${node.attrs.label ?? node.attrs.id}`,
        renderHTML: ({ node }) => [
          "span",
          { "data-mention": node.attrs.id },
          `@${node.attrs.label ?? node.attrs.id}`,
        ],
        suggestion: list("mention", "@", false, open),
      }),
    has("slash") &&
      Extension.create({
        name: "slash",
        addProseMirrorPlugins() {
          return [
            Suggestion({
              editor: this.editor,
              ...list("slash", "/", true, open),
              // the choice is a function of the hook, given an editor without the "/…"
              command: ({ editor, range, props }) =>
                props.run(editor.chain().focus().deleteRange(range)),
            }),
          ];
        },
      }),
  ].filter(Boolean);

  const editor = new Editor({
    element,
    extensions,
    content: options.content ?? "",
    editable: options.editable,
    injectCSS: false,
    // A saved document may hold a part that this editor was not given.
    enableContentCheck: false,
    editorProps: {
      attributes: options.attributes,
      handlePaste: (_view, event) => files(event.clipboardData, event),
      handleDrop: (view, event, _slice, moved) => {
        if (moved) return false;
        const at = view.posAtCoords({
          left: event.clientX,
          top: event.clientY,
        })?.pos;
        return files(event.dataTransfer, event, at);
      },
    },
    onUpdate: () => options.onChange(),
    onTransaction: () => options.onState(),
  });

  // A picture in the clipboard or the hand goes to the upload. Text that has a picture beside
  // it, as from a word processor, is pasted as text.
  function files(data, event, at) {
    const pictures = [...(data?.files ?? [])].filter((file) =>
      file.type.startsWith("image/"),
    );
    if (
      !pictures.length ||
      data.getData("text/plain").trim() ||
      !options.onFiles
    )
      return false;
    event.preventDefault();
    if (at !== undefined) editor.commands.setTextSelection(at);
    options.onFiles(pictures);
    return true;
  }

  return editor;
}

/** Runs a button. `link` and `image` ask for an address first, so the hook does those. */
export function run(editor, name) {
  const chain = editor.chain().focus();
  TOOLS[name]?.run?.(chain).run();
}

export function state(editor, name) {
  const tool = TOOLS[name];
  if (!tool) return { on: false, can: true };
  const on =
    typeof tool.on === "string"
      ? editor.isActive(tool.on)
      : (tool.on?.(editor) ?? false);
  return {
    on,
    can: editor.isEditable && (tool.can?.(editor) ?? true),
    toggles: !!tool.on,
  };
}

export function setLink(editor, typed) {
  const chain = editor.chain().focus().extendMarkRange("link");
  if (!typed.trim()) return chain.unsetLink().run();
  const href = asLink(typed);
  if (!href) return false;
  if (editor.state.selection.empty && !editor.isActive("link")) {
    const text = {
      type: "text",
      text: typed.trim(),
      marks: [{ type: "link", attrs: { href } }],
    };
    return chain.insertContent(text).run();
  }
  return chain.setLink({ href }).run();
}

export function setImage(editor, src, alt) {
  const address = imageAddress(src);
  if (!address) return false;
  return editor
    .chain()
    .focus()
    .setImage({ src: address, alt: alt ?? "" })
    .run();
}

/** A picture that was uploaded: after one that is chosen, not in its place. */
export function addImage(editor, src, alt) {
  const { node, to } = editor.state.selection;
  const address = imageAddress(src);
  if (!node || !address) return setImage(editor, src, alt);
  const attrs = { src: address, alt: alt ?? "" };
  return editor
    .chain()
    .focus()
    .insertContentAt(to, { type: "image", attrs })
    .run();
}

/**
 * What is saved: nothing for a text in which nothing was written. The editor keeps an empty
 * line at the end, to go on after a list or a table; that one is not saved.
 */
export function value(editor) {
  if (editor.isEmpty) return "";
  const doc = editor.getJSON();
  const last = doc.content.at(-1);
  if (doc.content.length > 1 && last.type === "paragraph" && !last.content)
    doc.content.pop();
  return JSON.stringify(doc);
}
export const letters = (editor) => editor.storage.characterCount.characters();
