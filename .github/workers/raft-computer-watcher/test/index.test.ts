import { exports } from "cloudflare:workers";
import { describe, expect, it } from "vite-plus/test";
import { checkAndDispatch, compareVersions } from "../src/index.ts";

const RELEASE_ID = "316c35b3-424e-4a5f-97a8-f9e4bc13c4ce";

function mockFetch(handlers: {
	versions?: Record<string, { version: string; id: string }>;
	formulaVersion?: string;
	activeRuns?: string[];
	dispatches?: Array<{ url: string; body: unknown }>;
}): typeof fetch {
	return (async (input: RequestInfo | URL, init?: RequestInit) => {
		const url = typeof input === "string" ? input : input instanceof URL ? input.href : input.url;

		if (url.startsWith("https://hands.build/")) {
			const parsed = new URL(url);
			const target = `${parsed.searchParams.get("platform")}-${parsed.searchParams.get("arch")}`;
			const entry = handlers.versions?.[target] ?? { version: "1.62.0", id: RELEASE_ID };
			return Response.json({ release: entry });
		}

		if (url.includes("/contents/Formula/raft-computer.rb")) {
			const v = handlers.formulaVersion ?? "1.61.0";
			return new Response(`class RaftComputer < Formula\n  version "${v}"\nend\n`);
		}

		if (url.includes("/actions/workflows/bump.yml/runs")) {
			const runs = (handlers.activeRuns ?? []).map((status) => ({ status }));
			return Response.json({ workflow_runs: runs });
		}

		if (url.endsWith("/dispatches")) {
			handlers.dispatches?.push({
				url,
				body: typeof init?.body === "string" ? JSON.parse(init.body) : null,
			});
			return new Response(null, { status: 204 });
		}

		return new Response("unexpected url", { status: 500 });
	}) as typeof fetch;
}

describe("raft-computer-watcher", () => {
	it("returns 404 on HTTP fetch", async () => {
		const response = await exports.default.fetch("https://example.com/");
		expect(response.status).toBe(404);
	});

	it("compares semver numerically", () => {
		expect(compareVersions("1.61.0", "1.53.0")).toBeGreaterThan(0);
		expect(compareVersions("1.61.0", "1.61.0")).toBe(0);
		expect(compareVersions("1.9.0", "1.10.0")).toBeLessThan(0);
	});

	it("dispatches when upstream is newer and no run is active", async () => {
		const dispatches: Array<{ url: string; body: unknown }> = [];
		const result = await checkAndDispatch(
			"alexkuang0/homebrew-tap",
			"ghp_test",
			mockFetch({ formulaVersion: "1.61.0", dispatches }),
		);
		expect(result).toEqual({
			action: "dispatched",
			current: "1.61.0",
			latest: "1.62.0",
			releaseId: RELEASE_ID,
		});
		expect(dispatches).toHaveLength(1);
		expect(dispatches[0].body).toEqual({
			event_type: "bump-raft-computer",
			client_payload: { version: "1.62.0", release_id: RELEASE_ID },
		});
	});

	it("skips when already up to date", async () => {
		const dispatches: Array<{ url: string; body: unknown }> = [];
		const result = await checkAndDispatch(
			"alexkuang0/homebrew-tap",
			"ghp_test",
			mockFetch({ formulaVersion: "1.62.0", dispatches }),
		);
		expect(result).toEqual({ action: "up-to-date", current: "1.62.0", latest: "1.62.0" });
		expect(dispatches).toHaveLength(0);
	});

	it("skips when targets disagree mid-rollout", async () => {
		const dispatches: Array<{ url: string; body: unknown }> = [];
		const result = await checkAndDispatch(
			"alexkuang0/homebrew-tap",
			"ghp_test",
			mockFetch({
				versions: {
					"darwin-arm64": { version: "1.62.0", id: RELEASE_ID },
					"linux-x64": { version: "1.61.0", id: "00000000-0000-0000-0000-000000000000" },
				},
				dispatches,
			}),
		);
		expect(result).toEqual({ action: "skipped", reason: "targets-disagree" });
		expect(dispatches).toHaveLength(0);
	});

	it("skips when bump.yml already has an active run", async () => {
		const dispatches: Array<{ url: string; body: unknown }> = [];
		const result = await checkAndDispatch(
			"alexkuang0/homebrew-tap",
			"ghp_test",
			mockFetch({ activeRuns: ["in_progress"], dispatches }),
		);
		expect(result).toEqual({
			action: "skipped",
			reason: "workflow-active",
			current: "1.61.0",
			latest: "1.62.0",
		});
		expect(dispatches).toHaveLength(0);
	});
});
