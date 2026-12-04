// Pupdates relay tests: node --test pupdates/relay/test/
import test from "node:test";
import assert from "node:assert/strict";
import worker, { discordPayload, sameSecret, cleanName, sha256, missingSettings } from "../worker.js";

class KV {
  constructor() { this.m = new Map(); }
  async get(k) { return this.m.has(k) ? this.m.get(k) : null; }
  async put(k, v) { this.m.set(k, v); }
  async delete(k) { this.m.delete(k); }
}

function setup() {
  const sent = [];
  globalThis.fetch = async (url, init) => {
    sent.push({ url, form: init.body });
    return new Response(JSON.stringify({ id: "42" }), { status: 200 });
  };
  const env = { DISCORD_WEBHOOK_URL: "https://discord.com/api/webhooks/1/secret", ADMIN_KEY: "admin-pass", PUPDATES: new KV() };
  return { env, sent };
}
const call = (env, path, init = {}) => worker.fetch(new Request("https://relay.example" + path, init), env);
const admin = (env, path, init = {}) => call(env, path, { ...init, headers: { ...(init.headers || {}), "x-admin-key": "admin-pass" } });

test("helpers", async () => {
  assert.ok(sameSecret("abc", "abc") && !sameSecret("abc", "abd") && !sameSecret("", "") && !sameSecret("a", "ab"));
  assert.equal(cleanName("  Pup  Alt "), "Pup Alt");
  assert.equal(cleanName("<script>"), null);
  assert.equal((await sha256("x")).length, 64);
  const p = discordPayload({ title: "T", message: "M", ping: "@everyone" }, { name: "Bob", canPing: false }, "pupdates.png");
  assert.equal(p.content, undefined, "no ping for someone not allowed to ping");
  assert.deepEqual(p.allowed_mentions, { parse: [] });
  assert.equal(p.embeds[0].image.url, "attachment://pupdates.png");
  assert.match(p.embeds[0].footer.text, /Posted by Bob/);
  const plain = discordPayload({ message: "hi", embed: false, ping: "@here" }, { name: "Owner", canPing: true });
  assert.ok(plain.content.startsWith("@here\nhi") && plain.content.includes("-# Posted by Owner"));
});

test("whitelist: add, post, remove", async () => {
  const { env, sent } = setup();
  assert.equal((await call(env, "/admin/users")).status, 401, "admin needs the admin key");
  const add = await (await admin(env, "/admin/users", { method: "POST", body: JSON.stringify({ name: "Alt Pup" }) })).json();
  assert.ok(add.key.startsWith("pup_"));
  assert.ok(![...env.PUPDATES.m.values()].some((v) => v.includes(add.key)), "keys are stored hashed");
  const list = await (await admin(env, "/admin/users")).json();
  assert.deepEqual(list.map((u) => u.name), ["Alt Pup"]);
  const me = await (await call(env, "/me", { headers: { authorization: "Bearer " + add.key } })).json();
  assert.equal(me.name, "Alt Pup");

  const form = new FormData();
  form.append("payload", JSON.stringify({ title: "Hello", message: "World", ping: "@everyone" }));
  form.append("image", new Blob([new Uint8Array([137, 80, 78, 71])], { type: "image/png" }), "cat.png");
  const res = await call(env, "/post", { method: "POST", body: form, headers: { authorization: "Bearer " + add.key } });
  const out = await res.json();
  assert.equal(res.status, 200);
  assert.equal(out.id, "42");
  assert.equal(out.pingDropped, true);
  assert.equal(sent[0].url, "https://discord.com/api/webhooks/1/secret?wait=true");
  const payload = JSON.parse(sent[0].form.get("payload_json"));
  assert.equal(payload.embeds[0].title, "Hello");
  assert.ok(sent[0].form.get("files[0]"), "the picture is forwarded");

  assert.equal((await call(env, "/post", { method: "POST", body: form, headers: { authorization: "Bearer nope" } })).status, 401);
  await admin(env, "/admin/users/" + encodeURIComponent("Alt Pup"), { method: "DELETE" });
  assert.equal((await call(env, "/me", { headers: { authorization: "Bearer " + add.key } })).status, 401, "removed: the key stops working");
});

test("post picture and the webhook's own picture", async () => {
  const { env, sent } = setup();
  const p = discordPayload({ message: "x", avatarUrl: "https://example.com/a.png" }, { name: "Bob" });
  assert.equal(p.avatar_url, "https://example.com/a.png");
  assert.equal(discordPayload({ message: "x", avatarUrl: "javascript:alert(1)" }, { name: "Bob" }).avatar_url, undefined);
  assert.equal((await call(env, "/admin/avatar", { method: "POST", body: "{}" })).status, 401);
  const bad = await admin(env, "/admin/avatar", { method: "POST", body: JSON.stringify({ avatar: "data:text/html;base64,AAAA" }) });
  assert.equal(bad.status, 400);
  const ok = await admin(env, "/admin/avatar", { method: "POST", body: JSON.stringify({ avatar: "data:image/png;base64,iVBORw0KGgo=" }) });
  assert.equal(ok.status, 200);
  assert.equal(sent[0].url, "https://discord.com/api/webhooks/1/secret");
});

test("bot mode: posts through the bot into its channel", async () => {
  const sent = [];
  globalThis.fetch = async (url, init) => {
    sent.push({ url, init });
    return new Response(JSON.stringify({ id: "77" }), { status: 200 });
  };
  const env = { DISCORD_BOT_TOKEN: "bot.token.here", DISCORD_CHANNEL_ID: "555", ADMIN_KEY: "admin-pass", PUPDATES: new KV() };
  const add = await (await admin(env, "/admin/users", { method: "POST", body: JSON.stringify({ name: "Alt Pup" }) })).json();
  const form = new FormData();
  form.append("payload", JSON.stringify({ title: "Hello", message: "World", username: "Fake", avatarUrl: "https://x.y/a.png" }));
  const res = await call(env, "/post", { method: "POST", body: form, headers: { authorization: "Bearer " + add.key } });
  assert.equal(res.status, 200);
  assert.equal(sent[0].url, "https://discord.com/api/v10/channels/555/messages");
  assert.equal(sent[0].init.headers.authorization, "Bot bot.token.here");
  const payload = JSON.parse(sent[0].init.body.get("payload_json"));
  assert.equal(payload.username, undefined);
  assert.equal(payload.avatar_url, undefined);
  assert.match(payload.embeds[0].footer.text, /Posted by Alt Pup/);
  const av = await admin(env, "/admin/avatar", { method: "POST", body: JSON.stringify({ avatar: null, name: "Pup News" }) });
  assert.equal(av.status, 200);
  assert.equal(sent[1].url, "https://discord.com/api/v10/users/@me");
  assert.deepEqual(JSON.parse(sent[1].init.body), { avatar: null, username: "Pup News" });
});

test("limits", async () => {
  const { env } = setup();
  const add = await (await admin(env, "/admin/users", { method: "POST", body: JSON.stringify({ name: "Spammer" }) })).json();
  const send = (extra) => {
    const f = new FormData();
    f.append("payload", JSON.stringify({ message: "x" }));
    if (extra) f.append("image", extra, "f.bin");
    return call(env, "/post", { method: "POST", body: f, headers: { authorization: "Bearer " + add.key } });
  };
  assert.equal((await send(new Blob(["x"], { type: "text/plain" }))).status, 400, "only pictures");
  let last;
  for (let i = 0; i < 11; i++) last = await send();
  assert.equal(last.status, 429, "rate limited after 10 a minute");
  const bad = await admin(env, "/admin/users", { method: "POST", body: JSON.stringify({ name: "" }) });
  assert.equal(bad.status, 400);
});

test("a relay that is not set up says which names are missing, never values", async () => {
  assert.deepEqual(missingSettings({ DISCORD_BOT_TOKEN: "t", ADMIN_KEY: "a", PUPDATES: {} }), ["DISCORD_CHANNEL_ID (Text)"]);
  assert.deepEqual(missingSettings({ DISCORD_WEBHOOK_URL: "w", ADMIN_KEY: "a", PUPDATES: {} }), []);
  const env = { DISCORD_BOT_TOKEN: "secret-token-value", DISCORD_CHANNEL_ID: "1", ADMIN_KEY: "admin-pass", pupdates: {} };
  const res = await worker.fetch(new Request("https://relay.example/"), env);
  const body = await res.json();
  assert.equal(res.status, 500);
  assert.deepEqual(body.missing, ["PUPDATES (KV namespace binding)"]);
  assert.deepEqual(body.found, ["ADMIN_KEY", "DISCORD_BOT_TOKEN", "DISCORD_CHANNEL_ID", "pupdates"]);
  assert.ok(!JSON.stringify(body).includes("secret-token-value") && !JSON.stringify(body).includes("admin-pass"));
});
