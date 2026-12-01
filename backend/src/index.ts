// Prochain Train's notification backend.
//
//   POST /follow   {followId, token, lang}, with "Authorization: Bearer <Firebase ID token>"
//                  Sends "you're following train N" to the device, and records it
//                  in the user's notifications. Called by the app when the user
//                  follows a train.
//   cron, every minute
//                  Sends the reminders that are due: 10 minutes before each
//                  followed train leaves.

import { env } from "cloudflare:workers";

import { Firebase, plain } from "./firebase.ts";
import { verifyIdToken, type ServiceAccount } from "./google.ts";
import { departureReminder, followConfirmation, language, tunisClock } from "./messages.ts";

function firebase(): Firebase {
	const raw = env.FIREBASE_SERVICE_ACCOUNT;
	if (!raw) throw new Error("FIREBASE_SERVICE_ACCOUNT is not set");
	return new Firebase(JSON.parse(raw) as ServiceAccount, env.FIREBASE_PROJECT_ID);
}

function json(status: number, body: unknown): Response {
	return new Response(JSON.stringify(body), {
		status,
		headers: { "Content-Type": "application/json" },
	});
}

interface FollowFields {
	number: number;
	station: string;
	stationLabel?: string;
	stationId: string;
	trainId: string;
	departure: Date;
	notified: boolean;
}

function routeOf(follow: FollowFields): string {
	return `/train/${encodeURIComponent(follow.trainId)}?station=${encodeURIComponent(follow.stationId)}`;
}

async function confirmFollow(request: Request): Promise<Response> {
	const auth = request.headers.get("Authorization") ?? "";
	if (!auth.startsWith("Bearer ")) return json(401, { error: "missing ID token" });
	let uid: string;
	try {
		uid = await verifyIdToken(auth.slice(7), env.FIREBASE_PROJECT_ID);
	} catch (error) {
		return json(401, { error: `invalid ID token: ${(error as Error).message}` });
	}

	let body: { followId?: unknown; token?: unknown; lang?: unknown };
	try {
		body = await request.json();
	} catch {
		return json(400, { error: "body must be JSON" });
	}
	const { followId, token } = body;
	if (typeof followId !== "string" || !/^[A-Za-z0-9]{1,64}$/.test(followId)) {
		return json(400, { error: "followId" });
	}
	if (typeof token !== "string" || token.length < 20 || token.length > 4096) {
		return json(400, { error: "token" });
	}
	const lang = language(body.lang);

	const fb = firebase();
	// The follow is read from Firestore, under the caller's own user: the
	// request can only ask about the caller's trains.
	const follow = (await fb.get(`users/${uid}/follows/${followId}`)) as
		| FollowFields
		| undefined;
	if (!follow) return json(404, { error: "no such follow" });

	const message = followConfirmation(lang, {
		number: follow.number,
		station: follow.stationLabel ?? follow.station,
		time: tunisClock(follow.departure),
	});
	const route = routeOf(follow);
	const sent = await fb.send(token, message, route);
	if (!sent) return json(410, { error: "FCM token rejected" });
	await fb.add(`users/${uid}/notifications`, {
		...message,
		route,
		read: false,
		createdAt: new Date(),
	});
	return json(200, { ok: true });
}

/** Sends every reminder that is due. */
async function sendReminders(now: Date): Promise<number> {
	const fb = firebase();
	let sent = 0;
	for (const doc of await fb.dueFollows(now)) {
		// .../documents/users/{uid}/follows/{id}
		const path = doc.name.split("/documents/")[1]!;
		const uid = path.split("/")[1]!;
		const follow = plain({ mapValue: { fields: doc.fields ?? {} } }) as FollowFields;
		// Marked first, so a failure never sends the same reminder twice.
		await fb.update(path, { notified: true });

		const user = (await fb.get(`users/${uid}`)) ?? {};
		const tokens = (user.fcmTokens as string[] | undefined) ?? [];
		const minutes = Math.max(
			0,
			Math.round((follow.departure.getTime() - now.getTime()) / 60_000),
		);
		// A train that left long ago: nothing to remind.
		if (follow.departure.getTime() < now.getTime() - 5 * 60_000) continue;
		const message = departureReminder(
			language(user.lang),
			{
				number: follow.number,
				station: follow.stationLabel ?? follow.station,
				time: tunisClock(follow.departure),
			},
			minutes,
		);
		const route = routeOf(follow);
		let delivered = false;
		for (const token of tokens) {
			try {
				delivered = (await fb.send(token, message, route)) || delivered;
			} catch (error) {
				console.error("reminder failed", error);
			}
		}
		await fb.add(`users/${uid}/notifications`, {
			...message,
			route,
			read: false,
			createdAt: new Date(),
		});
		if (delivered) sent++;
	}
	return sent;
}

export default {
	async fetch(request) {
		const url = new URL(request.url);
		if (request.method === "POST" && url.pathname === "/follow") {
			try {
				return await confirmFollow(request);
			} catch (error) {
				console.error(error);
				return json(500, { error: (error as Error).message });
			}
		}
		if (request.method === "GET" && url.pathname === "/") {
			return json(200, {
				service: "prochain-train-notify",
				configured: Boolean(env.FIREBASE_SERVICE_ACCOUNT),
			});
		}
		return json(404, { error: "not found" });
	},

	async scheduled(controller, _env, ctx) {
		ctx.waitUntil(
			sendReminders(new Date(controller.scheduledTime)).then(
				(n) => n && console.log(`sent ${n} reminders`),
				(error) => console.error("reminders failed", error),
			),
		);
	},
} satisfies ExportedHandler<Env>;
