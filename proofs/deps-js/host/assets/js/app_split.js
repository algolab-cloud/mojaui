// "/split": built with --splitting --format=esm and loaded with
// <script type="module">. Select is imported statically; menu is loaded on
// demand, so it arrives as a separate chunk that shares the UI SDK core.
import "./live";
import "fake_pkg/select";

import("fake_pkg/menu");
