import { env } from "cloudflare:workers";

const FEED_URL = "https://hands.build/public/v2/apps/raft-computer-cli/updates/check";
const TARGETS = ["darwin-arm64", "darwin-x64", "linux-arm64", "linux-x64"] as const;
const FORMULA_PATH = "Formula/raft-computer.rb";
const WORKFLOW_FILE = "bump.yml";
const DISPATCH_EVENT = "bump-raft-computer";
const VERSION_RE = /^\d+\.\d+\.\d+$/;
const UUID_RE = /^[0-9a-f-]{36}$/;
const FORMULA_VERSION_RE = /^  version "([^"]+)"$/m;

interface FeedResponse {
	release?: {
		id?: string;
		version?: string;
	};
}

interface WorkflowRunsResponse {
	workflow_runs?: Array<{
		status?: string;
	}>;
}

export type CheckResult =
	| { action: "skipped"; reason: string; current?: string; latest?: string }
	| { action: "up-to-date"; current: string; latest: string }
	| { action: "dispatched"; current: string; latest: string; releaseId: string };

export function compareVersions(a: string, b: string): number {
	const pa = a.split(".").map(Number);
	const pb = b.split(".").map(Number);
	for (let i = 0; i < Math.max(pa.length, pb.length); i++) {
		const diff = (pa[i] ?? 0) - (pb[i] ?? 0);
		if (diff !== 0) return diff;
	}
	return 0;
}

function githubHeaders(
	token: string,
	accept = "application/vnd.github+json",
): Record<string, string> {
	return {
		Accept: accept,
		Authorization: `Bearer ${token}`,
		"User-Agent": "raft-computer-watcher",
		"X-GitHub-Api-Version": "2022-11-28",
	};
}

export async function checkAndDispatch(
	repo: string,
	githubToken: string | undefined,
	fetchFn: typeof fetch = fetch,
): Promise<CheckResult> {
	if (!githubToken) {
		return { action: "skipped", reason: "missing-github-token" };
	}

	const feeds = await Promise.all(
		TARGETS.map(async (target) => {
			const [platform, arch] = target.split("-");
			const url = `${FEED_URL}?product_type=cli-binary&current_version=0.0.0&current_version_code=0&platform=${platform}&arch=${arch}&channel=main`;
			const res = await fetchFn(url);
			if (!res.ok) {
				throw new Error(`Hands feed ${target} returned HTTP ${res.status}`);
			}
			return (await res.json()) as FeedResponse;
		}),
	);

	const releases = new Set(
		feeds.map((feed) => `${feed.release?.version ?? ""}|${feed.release?.id ?? ""}`),
	);
	if (releases.size !== 1) {
		return { action: "skipped", reason: "targets-disagree" };
	}

	const [latest, releaseId] = [...releases][0].split("|");
	if (!VERSION_RE.test(latest) || !UUID_RE.test(releaseId)) {
		throw new Error(`Unexpected release metadata: version=${latest} id=${releaseId}`);
	}

	const formulaRes = await fetchFn(
		`https://api.github.com/repos/${repo}/contents/${FORMULA_PATH}`,
		{ headers: githubHeaders(githubToken, "application/vnd.github.raw+json") },
	);
	if (!formulaRes.ok) {
		throw new Error(`GitHub contents API returned HTTP ${formulaRes.status}`);
	}
	const formulaText = await formulaRes.text();
	const match = FORMULA_VERSION_RE.exec(formulaText);
	if (!match || !VERSION_RE.test(match[1])) {
		throw new Error(`Could not parse version from ${FORMULA_PATH}`);
	}
	const current = match[1];

	if (compareVersions(latest, current) <= 0) {
		return { action: "up-to-date", current, latest };
	}

	const runsRes = await fetchFn(
		`https://api.github.com/repos/${repo}/actions/workflows/${WORKFLOW_FILE}/runs?per_page=5`,
		{ headers: githubHeaders(githubToken) },
	);
	if (runsRes.ok) {
		const runs = (await runsRes.json()) as WorkflowRunsResponse;
		const active = runs.workflow_runs?.some(
			(run) => run.status === "in_progress" || run.status === "queued" || run.status === "waiting",
		);
		if (active) {
			return { action: "skipped", reason: "workflow-active", current, latest };
		}
	}

	const dispatchRes = await fetchFn(`https://api.github.com/repos/${repo}/dispatches`, {
		method: "POST",
		headers: {
			...githubHeaders(githubToken),
			"Content-Type": "application/json",
		},
		body: JSON.stringify({
			event_type: DISPATCH_EVENT,
			client_payload: { version: latest, release_id: releaseId },
		}),
	});
	if (!dispatchRes.ok) {
		throw new Error(`GitHub dispatch API returned HTTP ${dispatchRes.status}`);
	}

	return { action: "dispatched", current, latest, releaseId };
}

export default {
	fetch(): Response {
		return new Response("Not Found", { status: 404 });
	},

	async scheduled(): Promise<void> {
		const result = await checkAndDispatch(env.GITHUB_REPO, env.GITHUB_TOKEN);
		console.log(JSON.stringify(result));
	},
} satisfies ExportedHandler;
