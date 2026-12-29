// A second person for local testing, without a second phone. Talks to the local backend and local mailbox only.
//
//   node infrastructure/dev/partner.mjs signup Juno          new account and character
//   node infrastructure/dev/partner.mjs join K7M4RX2P        enter the code the app shows, and confirm
//   node infrastructure/dev/partner.mjs status SLEEPING 60   share a moment, optionally for N minutes (5 or more)
//   node infrastructure/dev/partner.mjs send HUG             send a response
//   node infrastructure/dev/partner.mjs invite|confirm|clear|look|pause|resume|disconnect|show|code <email>
import { randomUUID } from 'node:crypto';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const API = 'http://localhost:8080';
const MAIL = 'http://localhost:8025';
const file = join(tmpdir(), 'moly-dev-partner.json');
const me = existsSync(file) ? JSON.parse(readFileSync(file, 'utf8')) : {};
const [command, value, extra] = process.argv.slice(2);

async function call(method, path, body, token = me.access) {
  const response = await fetch(API + path, {
    method,
    headers: {
      'Content-Type': 'application/json',
      'Idempotency-Key': randomUUID(),
      ...(token && { Authorization: `Bearer ${token}` }),
    },
    body: body && JSON.stringify(body),
  });
  const text = await response.text();
  if (response.status === 401 && me.refresh && !path.startsWith('/v1/auth')) {
    keep(await call('POST', '/v1/auth/refresh', { refreshToken: me.refresh }, null));
    return call(method, path, body);
  }
  if (!response.ok) throw new Error(`${method} ${path} → ${response.status} ${text}`);
  return text ? JSON.parse(text) : null;
}

function keep(tokens) {
  Object.assign(me, { access: tokens.accessToken, refresh: tokens.refreshToken });
  writeFileSync(file, JSON.stringify(me));
}

async function mailedCode(email) {
  for (let i = 0; i < 20; i++) {
    const found = await (await fetch(`${MAIL}/api/v1/search?query=${encodeURIComponent(`to:"${email}"`)}`)).json();
    if (found.messages?.length) {
      const mail = await (await fetch(`${MAIL}/api/v1/message/${found.messages[0].ID}`)).json();
      return mail.Text.match(/\b\d{6}\b/)[0];
    }
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error('no mail arrived');
}

const pair = () => call('GET', '/v1/pair');
const commands = {
  code: async () => mailedCode(value),
  signup: async () => {
    const email = `${value.toLowerCase()}-${Date.now()}@example.com`;
    delete me.access;
    await call('POST', '/v1/auth/code', { email });
    keep(await call('POST', '/v1/auth/verify', { email, code: await mailedCode(email) }));
    return call('PUT', '/v1/me/character', { nickname: value, look: extra ? JSON.parse(extra) : {} });
  },
  invite: () => call('POST', '/v1/invites'),
  join: async () => {
    const invite = await call('POST', '/v1/invites/claim', { code: value });
    return call('POST', `/v1/invites/${invite.inviteId}/confirm`, { consent: true });
  },
  confirm: async () => call('POST', `/v1/invites/${(await call('GET', '/v1/invites/current')).inviteId}/confirm`, { consent: true }),
  status: async () => call('PUT', '/v1/pair/status', { pairId: (await pair()).pairId, kind: value, ...(extra && { durationMinutes: +extra }) }),
  clear: async () => {
    const now = await pair();
    return call('DELETE', `/v1/pair/status?pairId=${now.pairId}`);
  },
  send: async () => call('POST', '/v1/pair/interactions', { pairId: (await pair()).pairId, kind: value }),
  look: async () => call('PUT', '/v1/me/character', { nickname: (await call('GET', '/v1/me')).nickname, look: JSON.parse(value) }),
  pause: async () => call('PUT', '/v1/pair/sharing', { pairId: (await pair()).pairId, paused: true }),
  resume: async () => call('PUT', '/v1/pair/sharing', { pairId: (await pair()).pairId, paused: false }),
  disconnect: async () => call('DELETE', `/v1/pair?pairId=${(await pair()).pairId}`),
  show: pair,
};
if (!commands[command]) throw new Error(`one of: ${Object.keys(commands).join(', ')}`);
const result = await commands[command]();
if (result !== null) console.log(typeof result === 'string' ? result : JSON.stringify(result, null, 1));
