// Google APIs from a Worker: an OAuth access token for the Firebase service
// account (to call FCM and Firestore), and verifying Firebase ID tokens (to
// know which user calls). WebCrypto only, no dependencies.

export interface ServiceAccount {
	client_email: string;
	private_key: string;
	project_id: string;
}

const SCOPES = [
	"https://www.googleapis.com/auth/firebase.messaging",
	"https://www.googleapis.com/auth/datastore",
].join(" ");

const encoder = new TextEncoder();

export function base64url(data: ArrayBuffer | Uint8Array | string): string {
	const bytes =
		typeof data === "string" ? encoder.encode(data) : new Uint8Array(data);
	let binary = "";
	for (const b of bytes) binary += String.fromCharCode(b);
	return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

export function fromBase64url(text: string): Uint8Array {
	const base64 = text.replace(/-/g, "+").replace(/_/g, "/");
	const padded = base64 + "=".repeat((4 - (base64.length % 4)) % 4);
	return Uint8Array.from(atob(padded), (c) => c.charCodeAt(0));
}

async function importPrivateKey(pem: string): Promise<CryptoKey> {
	const body = pem
		.replace(/-----(BEGIN|END) PRIVATE KEY-----/g, "")
		.replace(/\s+/g, "");
	return crypto.subtle.importKey(
		"pkcs8",
		Uint8Array.from(atob(body), (c) => c.charCodeAt(0)),
		{ name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
		false,
		["sign"],
	);
}

let cached: { token: string; expires: number } | undefined;

/** An access token for the service account, reused until shortly before it expires. */
export async function accessToken(account: ServiceAccount): Promise<string> {
	const now = Math.floor(Date.now() / 1000);
	if (cached && cached.expires - 60 > now) return cached.token;
	const header = base64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
	const claims = base64url(
		JSON.stringify({
			iss: account.client_email,
			scope: SCOPES,
			aud: "https://oauth2.googleapis.com/token",
			iat: now,
			exp: now + 3600,
		}),
	);
	const key = await importPrivateKey(account.private_key);
	const signature = await crypto.subtle.sign(
		"RSASSA-PKCS1-v1_5",
		key,
		encoder.encode(`${header}.${claims}`),
	);
	const response = await fetch("https://oauth2.googleapis.com/token", {
		method: "POST",
		headers: { "Content-Type": "application/x-www-form-urlencoded" },
		body: new URLSearchParams({
			grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
			assertion: `${header}.${claims}.${base64url(signature)}`,
		}),
	});
	if (!response.ok) {
		throw new Error(`Google token: ${response.status} ${await response.text()}`);
	}
	const result = (await response.json()) as { access_token: string; expires_in: number };
	cached = { token: result.access_token, expires: now + result.expires_in };
	return result.access_token;
}

const JWKS_URL =
	"https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com";

interface Jwk extends JsonWebKey {
	kid: string;
}

let keys: { list: Jwk[]; expires: number } | undefined;

async function signingKeys(): Promise<Jwk[]> {
	if (keys && keys.expires > Date.now()) return keys.list;
	const response = await fetch(JWKS_URL);
	if (!response.ok) throw new Error(`Google keys: ${response.status}`);
	const maxAge = /max-age=(\d+)/.exec(response.headers.get("Cache-Control") ?? "");
	const list = ((await response.json()) as { keys: Jwk[] }).keys;
	keys = { list, expires: Date.now() + (maxAge ? Number(maxAge[1]) : 3600) * 1000 };
	return list;
}

/**
 * The user ID in a Firebase ID token, after checking its signature, project,
 * issuer and dates (https://firebase.google.com/docs/auth/admin/verify-id-tokens).
 * Throws when the token isn't valid.
 */
export async function verifyIdToken(token: string, projectId: string): Promise<string> {
	const parts = token.split(".");
	if (parts.length !== 3) throw new Error("malformed token");
	const [rawHeader, rawClaims, rawSignature] = parts as [string, string, string];
	const decoder = new TextDecoder();
	const header = JSON.parse(decoder.decode(fromBase64url(rawHeader))) as {
		alg: string;
		kid: string;
	};
	const claims = JSON.parse(decoder.decode(fromBase64url(rawClaims))) as {
		aud: string;
		iss: string;
		sub: string;
		exp: number;
		iat: number;
		auth_time: number;
	};
	if (header.alg !== "RS256") throw new Error("wrong algorithm");
	const jwk = (await signingKeys()).find((k) => k.kid === header.kid);
	if (!jwk) throw new Error("unknown key");
	const key = await crypto.subtle.importKey(
		"jwk",
		jwk,
		{ name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
		false,
		["verify"],
	);
	const valid = await crypto.subtle.verify(
		"RSASSA-PKCS1-v1_5",
		key,
		fromBase64url(rawSignature),
		encoder.encode(`${rawHeader}.${rawClaims}`),
	);
	if (!valid) throw new Error("bad signature");
	const now = Math.floor(Date.now() / 1000);
	if (claims.aud !== projectId) throw new Error("wrong audience");
	if (claims.iss !== `https://securetoken.google.com/${projectId}`) {
		throw new Error("wrong issuer");
	}
	if (claims.exp <= now || claims.iat > now + 300 || claims.auth_time > now + 300) {
		throw new Error("expired or not yet valid");
	}
	if (!claims.sub) throw new Error("no subject");
	return claims.sub;
}
