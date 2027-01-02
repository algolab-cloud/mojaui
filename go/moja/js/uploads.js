// Files, in LiveView's way, over requests. The page keeps the files that were
// chosen. The server hears of them with the change of the form, says in its
// answer which it takes, and gets those in pieces, one request each, so that
// every answer can show how far it is. What moja.Upload does in Go.
//
// The field says what the server knows: data-phx-active-refs are the files it
// holds, -preflighted-refs those it wants, -done-refs those it has, and
// -error-refs those with a mistake.
import { push } from "./commands.js";

const FIELD = "input[type=file][data-phx-upload-ref]";
const chosen = new WeakMap(); // field -> files
const refs = new WeakMap(); // file -> ref
const sending = new WeakSet(); // files on their way
const waiting = new Map(); // form -> what to do once its files have arrived
let count = 0;

const filesOf = (field) => chosen.get(field) ?? [];
const list = (field, name) => (field.getAttribute(`data-phx-${name}-refs`) ?? "").split(",").filter(Boolean);
const refOf = (file) => {
  if (!refs.has(file)) refs.set(file, String(count++));
  return refs.get(file);
};
const fieldsOf = (form) => [...form.elements].filter((el) => el.matches(FIELD));

/** The person chose files: they are added to those before, or take their place. */
export function track(field, files = [...field.files]) {
  if (!field.matches(FIELD)) return;
  if (!field.multiple) return void chosen.set(field, files);
  const before = filesOf(field);
  chosen.set(field, [...before, ...files.filter((file) => !before.includes(file))]);
  field.value = "";
}

/** What the server has to know of the files in a form, with its other fields. */
export function describe(form) {
  const all = {};
  for (const field of fieldsOf(form)) {
    const files = filesOf(field).filter((file) => file.size > 0);
    if (files.length)
      all[field.dataset.phxUploadRef] = files.map((file) => ({
        ref: refOf(file),
        name: file.name || refOf(file),
        relative_path: file.webkitRelativePath ?? "",
        size: file.size,
        type: file.type,
        last_modified: file.lastModified ?? 0,
      }));
  }
  return Object.keys(all).length ? { _uploads: JSON.stringify(all) } : {};
}

/** Of a script: gives files to a field, as if the person had chosen them. */
export function upload(around, name, files) {
  const field = [...around.querySelectorAll(FIELD)].find((one) => one.name === name);
  if (!field) return;
  track(field, [...files]);
  field.dispatchEvent(new Event("input", { bubbles: true }));
}

/** After an answer: lets go of what the server does not hold, and sends what it wants. */
export function sync(root) {
  for (const field of root.querySelectorAll(FIELD)) {
    const active = list(field, "active");
    chosen.set(
      field,
      filesOf(field).filter((file) => active.includes(refOf(file)) && !list(field, "done").includes(refOf(file))),
    );
    if (!active.length) field.value = "";
    if (active.length || field.hasAttribute("data-phx-error-refs")) field.removeAttribute("required");
    if (field.hasAttribute("data-phx-auto-upload") || waiting.has(field.form)) send(field);
  }
  for (const [form, done] of waiting) {
    if (!form.isConnected || fieldsOf(form).some((field) => field.hasAttribute("data-phx-error-refs"))) {
      waiting.delete(form);
      done(false);
    } else if (!pending(form)) {
      waiting.delete(form);
      done(true);
    }
  }
}

const pending = (form) => fieldsOf(form).some((field) => filesOf(field).length > 0);

/**
 * Before a form is sent: resolves to true once its files have arrived, and to
 * false when one of them cannot. Without files it gives true at once.
 */
export function arrived(form) {
  const fields = fieldsOf(form);
  if (fields.some((field) => field.hasAttribute("data-phx-error-refs"))) return false;
  if (!pending(form)) return true;
  return new Promise((done) => {
    waiting.get(form)?.(false);
    waiting.set(form, done);
    for (const field of fields) send(field);
  });
}

function send(field) {
  const wanted = list(field, "preflighted");
  const failed = list(field, "error");
  for (const file of filesOf(field))
    if (!sending.has(file) && wanted.includes(refOf(file)) && !failed.includes(refOf(file))) {
      sending.add(file);
      void pieces(field, file);
    }
}

async function pieces(field, file) {
  const size = Number(field.dataset.phxUploadSize);
  let tries = 0;
  for (let at = 0; at < file.size;) {
    const wanted = filesOf(field).includes(file) && !list(field, "error").includes(refOf(file));
    if (!field.isConnected || !wanted) break;
    const answered = await push(
      field,
      { event: field.dataset.phxUploadTo },
      {
        type: "upload",
        piece: {
          _upload: field.dataset.phxUploadRef,
          _entry: refOf(file),
          _at: String(at),
          _piece: file.slice(at, at + size),
        },
      },
    );
    if (answered) {
      at += size;
      tries = 0;
    } else if (++tries > 5) break;
    else await new Promise((again) => setTimeout(again, 500 * tries));
  }
  sending.delete(file);
}

// --- A picture that was chosen ----------------------------------------------

const shown = new WeakMap();

export function showPreviews(root) {
  const all = "img[data-phx-hook='Phoenix.LiveImgPreview']";
  for (const img of [...(root.matches?.(all) ? [root] : []), ...root.querySelectorAll(all)]) {
    if (shown.has(img)) continue;
    const field = document.getElementById(img.dataset.phxUploadRef);
    const file = field && filesOf(field).find((one) => refOf(one) === img.dataset.phxEntryRef);
    if (!file) continue;
    shown.set(img, URL.createObjectURL(file));
    img.src = shown.get(img);
  }
}

export function dropPreviews(root) {
  for (const img of [root, ...root.querySelectorAll("img[data-phx-entry-ref]")])
    if (shown.has(img)) {
      URL.revokeObjectURL(shown.get(img));
      shown.delete(img);
    }
}

// --- phx-drop-target ----------------------------------------------------------

const ACTIVE = "phx-drop-target-active";
const depth = new WeakMap(); // the parts inside the target that the drag is over

const targetOf = (e) => e.target instanceof Element && e.target.closest("[phx-drop-target]");

export function bindDrops(setClass) {
  window.addEventListener("dragover", (e) => e.preventDefault());
  window.addEventListener("dragenter", (e) => {
    const area = targetOf(e);
    if (!area || ![...(e.dataTransfer?.types ?? [])].includes("Files")) return;
    depth.set(area, (depth.get(area) ?? 0) + 1);
    setClass(area, ACTIVE, true);
  });
  window.addEventListener("dragleave", (e) => {
    const area = targetOf(e);
    if (!area || !depth.has(area)) return;
    depth.set(area, depth.get(area) - 1);
    if (depth.get(area) > 0) return;
    depth.delete(area);
    setClass(area, ACTIVE, false);
  });
  window.addEventListener("drop", (e) => {
    e.preventDefault();
    const area = targetOf(e);
    if (!area) return;
    depth.delete(area);
    setClass(area, ACTIVE, false);
    const field = document.getElementById(area.getAttribute("phx-drop-target"));
    const files = [...(e.dataTransfer?.files ?? [])];
    if (!field?.matches(FIELD) || field.disabled || !files.length) return;
    if (!field.multiple) field.files = e.dataTransfer.files;
    track(field, files);
    field.dispatchEvent(new Event("input", { bubbles: true }));
  });
}
