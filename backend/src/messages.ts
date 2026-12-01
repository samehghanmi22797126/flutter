// The notifications' text, in the user's language.

export type Language = "fr" | "en" | "ar";

export function language(value: unknown): Language {
	return value === "en" || value === "ar" ? value : "fr";
}

export interface TrainInfo {
	number: number;
	station: string;
	/** "08:05", Tunis time. */
	time: string;
}

export function followConfirmation(lang: Language, t: TrainInfo) {
	switch (lang) {
		case "en":
			return {
				title: `Following train ${t.number}`,
				body: `You'll be reminded 10 minutes before it leaves ${t.station} at ${t.time}.`,
			};
		case "ar":
			return {
				title: `أنت تتابع القطار ${t.number}`,
				body: `سنذكّرك قبل 10 دقائق من انطلاقه من ${t.station} على الساعة ${t.time}.`,
			};
		default:
			return {
				title: `Train ${t.number} suivi`,
				body: `Vous serez prévenu 10 minutes avant son départ de ${t.station} à ${t.time}.`,
			};
	}
}

export function departureReminder(lang: Language, t: TrainInfo, minutes: number) {
	const soon = minutes <= 1;
	switch (lang) {
		case "en":
			return {
				title: `Train ${t.number} ${soon ? "is leaving now" : `leaves in ${minutes} min`}`,
				body: `From ${t.station} at ${t.time}.`,
			};
		case "ar":
			return {
				title: soon
					? `القطار ${t.number} ينطلق الآن`
					: `القطار ${t.number} ينطلق بعد ${minutes} د`,
				body: `من ${t.station} على الساعة ${t.time}.`,
			};
		default:
			return {
				title: `Train ${t.number} ${soon ? "au départ" : `dans ${minutes} min`}`,
				body: `Départ de ${t.station} à ${t.time}.`,
			};
	}
}

/** "08:05" in Tunis (UTC+1, no daylight saving) for an instant. */
export function tunisClock(instant: Date): string {
	const tunis = new Date(instant.getTime() + 3600_000);
	const h = String(tunis.getUTCHours()).padStart(2, "0");
	const m = String(tunis.getUTCMinutes()).padStart(2, "0");
	return `${h}:${m}`;
}
