// Firestore and FCM over their REST APIs, with the service account's token.

import { accessToken, type ServiceAccount } from "./google.ts";

export type Value =
	| { stringValue: string }
	| { integerValue: string }
	| { doubleValue: number }
	| { booleanValue: boolean }
	| { timestampValue: string }
	| { nullValue: null }
	| { arrayValue: { values?: Value[] } }
	| { mapValue: { fields?: Record<string, Value> } };

export interface Doc {
	name: string;
	fields?: Record<string, Value>;
}

/** A Firestore value as plain JavaScript (timestamps become Dates). */
export function plain(value: Value | undefined): unknown {
	if (!value) return undefined;
	if ("stringValue" in value) return value.stringValue;
	if ("integerValue" in value) return Number(value.integerValue);
	if ("doubleValue" in value) return value.doubleValue;
	if ("booleanValue" in value) return value.booleanValue;
	if ("timestampValue" in value) return new Date(value.timestampValue);
	if ("arrayValue" in value) return (value.arrayValue.values ?? []).map(plain);
	if ("mapValue" in value) {
		return Object.fromEntries(
			Object.entries(value.mapValue.fields ?? {}).map(([k, v]) => [k, plain(v)]),
		);
	}
	return null;
}

export function toValue(v: unknown): Value {
	if (v === null || v === undefined) return { nullValue: null };
	if (v instanceof Date) return { timestampValue: v.toISOString() };
	if (typeof v === "boolean") return { booleanValue: v };
	if (typeof v === "number") {
		return Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v };
	}
	if (typeof v === "string") return { stringValue: v };
	if (Array.isArray(v)) return { arrayValue: { values: v.map(toValue) } };
	return {
		mapValue: {
			fields: Object.fromEntries(
				Object.entries(v as Record<string, unknown>).map(([k, x]) => [k, toValue(x)]),
			),
		},
	};
}

export class Firebase {
	private readonly account: ServiceAccount;
	readonly projectId: string;

	constructor(account: ServiceAccount, projectId: string) {
		this.account = account;
		this.projectId = projectId;
	}

	private get root() {
		return `projects/${this.projectId}/databases/(default)/documents`;
	}

	private async call(url: string, init: RequestInit = {}): Promise<Response> {
		const token = await accessToken(this.account);
		return fetch(url, {
			...init,
			headers: {
				Authorization: `Bearer ${token}`,
				"Content-Type": "application/json",
				...init.headers,
			},
		});
	}

	/** A document's fields as plain values, or `undefined` when it doesn't exist. */
	async get(path: string): Promise<Record<string, unknown> | undefined> {
		const response = await this.call(
			`https://firestore.googleapis.com/v1/${this.root}/${path}`,
		);
		if (response.status === 404) return undefined;
		if (!response.ok) throw new Error(`Firestore get ${path}: ${response.status}`);
		const doc = (await response.json()) as Doc;
		return plain({ mapValue: { fields: doc.fields ?? {} } }) as Record<string, unknown>;
	}

	/** Adds a document to a collection. */
	async add(collection: string, data: Record<string, unknown>): Promise<void> {
		const response = await this.call(
			`https://firestore.googleapis.com/v1/${this.root}/${collection}`,
			{
				method: "POST",
				body: JSON.stringify({ fields: (toValue(data) as { mapValue: { fields: Record<string, Value> } }).mapValue.fields }),
			},
		);
		if (!response.ok) {
			throw new Error(`Firestore add ${collection}: ${response.status} ${await response.text()}`);
		}
	}

	/** Sets some fields of a document. */
	async update(path: string, data: Record<string, unknown>): Promise<void> {
		const mask = Object.keys(data)
			.map((k) => `updateMask.fieldPaths=${encodeURIComponent(k)}`)
			.join("&");
		const response = await this.call(
			`https://firestore.googleapis.com/v1/${this.root}/${path}?${mask}`,
			{
				method: "PATCH",
				body: JSON.stringify({ fields: (toValue(data) as { mapValue: { fields: Record<string, Value> } }).mapValue.fields }),
			},
		);
		if (!response.ok) throw new Error(`Firestore update ${path}: ${response.status}`);
	}

	/**
	 * Follows not yet notified whose reminder is due, across all users (a
	 * collection-group query; needs the index in firestore.indexes.json).
	 */
	async dueFollows(now: Date, limit = 50): Promise<Doc[]> {
		const response = await this.call(
			`https://firestore.googleapis.com/v1/${this.root}:runQuery`,
			{
				method: "POST",
				body: JSON.stringify({
					structuredQuery: {
						from: [{ collectionId: "follows", allDescendants: true }],
						where: {
							compositeFilter: {
								op: "AND",
								filters: [
									{
										fieldFilter: {
											field: { fieldPath: "notified" },
											op: "EQUAL",
											value: { booleanValue: false },
										},
									},
									{
										fieldFilter: {
											field: { fieldPath: "notifyAt" },
											op: "LESS_THAN_OR_EQUAL",
											value: { timestampValue: now.toISOString() },
										},
									},
								],
							},
						},
						orderBy: [{ field: { fieldPath: "notifyAt" } }],
						limit,
					},
				}),
			},
		);
		if (!response.ok) {
			throw new Error(`Firestore query: ${response.status} ${await response.text()}`);
		}
		const rows = (await response.json()) as Array<{ document?: Doc }>;
		return rows.flatMap((r) => (r.document ? [r.document] : []));
	}

	/** Sends a push notification; `false` when the token is no longer valid. */
	async send(
		token: string,
		notification: { title: string; body: string },
		route: string,
	): Promise<boolean> {
		const response = await this.call(
			`https://fcm.googleapis.com/v1/projects/${this.projectId}/messages:send`,
			{
				method: "POST",
				body: JSON.stringify({
					message: {
						token,
						notification,
						data: { route },
						android: {
							priority: "HIGH",
							notification: { channel_id: "followed_trains" },
						},
					},
				}),
			},
		);
		if (response.status === 404 || response.status === 400) {
			// UNREGISTERED or INVALID_ARGUMENT: a stale token.
			console.warn("FCM rejected a token", response.status, await response.text());
			return false;
		}
		if (!response.ok) {
			throw new Error(`FCM: ${response.status} ${await response.text()}`);
		}
		return true;
	}
}
