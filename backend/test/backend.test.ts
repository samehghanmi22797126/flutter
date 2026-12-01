import assert from "node:assert/strict";
import { test } from "node:test";

import { plain, toValue } from "../src/firebase.ts";
import { base64url, fromBase64url } from "../src/google.ts";
import { departureReminder, followConfirmation, language, tunisClock } from "../src/messages.ts";

test("Tunis time is UTC+1", () => {
	assert.equal(tunisClock(new Date("2026-12-01T06:55:00Z")), "07:55");
	assert.equal(tunisClock(new Date("2026-12-01T23:30:00Z")), "00:30");
});

test("messages in the user's language, French by default", () => {
	const train = { number: 161, station: "Radès", time: "07:55" };
	assert.equal(followConfirmation("fr", train).title, "Train 161 suivi");
	assert.match(followConfirmation("en", train).body, /10 minutes before it leaves Radès at 07:55/);
	assert.match(followConfirmation("ar", train).title, /161/);
	assert.equal(departureReminder("fr", train, 10).title, "Train 161 dans 10 min");
	assert.equal(departureReminder("en", train, 0).title, "Train 161 is leaving now");
	assert.equal(language("de"), "fr");
	assert.equal(language("ar"), "ar");
});

test("Firestore values round-trip", () => {
	const data = {
		number: 161,
		station: "Rades",
		notified: false,
		departure: new Date("2026-12-01T06:55:00Z"),
		tokens: ["a", "b"],
	};
	const back = plain(toValue(data)) as typeof data;
	assert.deepEqual(back, data);
});

test("base64url", () => {
	const bytes = new Uint8Array([251, 255, 0, 1]);
	assert.equal(base64url(bytes), "-_8AAQ");
	assert.deepEqual(fromBase64url("-_8AAQ"), bytes);
});
