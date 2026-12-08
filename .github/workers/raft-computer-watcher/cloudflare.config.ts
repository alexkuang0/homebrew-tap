import { bindings, defineConfig, triggers } from "cf/config";
import * as entrypoint from "./src/index.ts" with { type: "cf-worker" };

export default defineConfig({
	worker: {
		name: "raft-computer-watcher",
		compatibilityDate: "2026-12-03",
		entrypoint,
		triggers: [triggers.scheduled({ schedule: "*/5 * * * *" })],
		env: {
			GITHUB_TOKEN: bindings.secret(),
			GITHUB_REPO: bindings.text("alexkuang0/homebrew-tap"),
		},
	},
});
