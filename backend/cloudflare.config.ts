import { bindings, defineConfig, triggers } from "cf/config";
import * as entrypoint from "./src/index.ts" with { type: "cf-worker" };

export default defineConfig({
	worker: {
		name: "prochain-train-notify",
		compatibilityDate: "2026-10-06",
		entrypoint,
		env: {
			FIREBASE_PROJECT_ID: bindings.text("prochain-train-tn"),
			// The Firebase service account key (JSON), from the Firebase console:
			// Project settings > Service accounts > Generate new private key.
			FIREBASE_SERVICE_ACCOUNT: bindings.secret(),
		},
		// Every minute: send the reminders that are due.
		triggers: [triggers.scheduled({ schedule: "* * * * *" })],
	},
});
