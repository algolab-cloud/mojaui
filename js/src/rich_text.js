// The editor of `rich_text`. The component's own hook asks for it when the first editor
// is on the page, so a host that splits its bundle downloads Tiptap only there.
let loading;

window.mojaRichText = () =>
  (loading ??= import("./shared/rich_text_editor.js").catch((error) => {
    // the next editor on the page tries again
    loading = null;
    throw error;
  }));
