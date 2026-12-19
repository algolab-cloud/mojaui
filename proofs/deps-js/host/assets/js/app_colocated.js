// "/colocated": no moja_ui.js. Each component file carries its own import in a
// Phoenix.LiveView.ColocatedJS script with manifest="moja_ui.js" (see
// lib/host_web/components/widgets.ex). A separate manifest keeps this page's
// bundle apart from app.js; with no `manifest` attribute the import lands in
// the default index.js that live.js already imports.
import "./live";
import "phoenix-colocated/host/moja_ui.js";
