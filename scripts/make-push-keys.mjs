// Makes the keys for browser alerts (Web Push) and the secret the alert function checks.
// Run once:  node scripts/make-push-keys.mjs
// It writes a file named `.env.push.local` in the project folder (never committed: `.env.*` is
// ignored) and prints ONLY the public key. Open the file, copy each value into the matching secret
// on the Supabase dashboard (Edge Functions > Secrets), then keep the file somewhere safe.
import { generateKeyPairSync, randomBytes } from 'node:crypto'
import { existsSync, writeFileSync } from 'node:fs'

const out = new URL('../.env.push.local', import.meta.url)
if (existsSync(out)) {
  console.error('.env.push.local already exists. Delete it first if you really want new keys.')
  process.exit(1)
}

const { publicKey, privateKey } = generateKeyPairSync('ec', { namedCurve: 'prime256v1' })
const pub = publicKey.export({ format: 'jwk' })
const prv = privateKey.export({ format: 'jwk' })
const b64u = (b) => Buffer.from(b).toString('base64url')
// The browser and the web-push library expect the raw 65-byte public point and the raw 32-byte private key.
const vapidPublic = b64u(Buffer.concat([Buffer.from([4]), Buffer.from(pub.x, 'base64url'), Buffer.from(pub.y, 'base64url')]))
const vapidPrivate = prv.d

const lines = [
  '# Alert keys. SECRET: do not share or commit. Copy each line into Supabase > Edge Functions > Secrets.',
  `VAPID_PUBLIC_KEY=${vapidPublic}`,
  `VAPID_PRIVATE_KEY=${vapidPrivate}`,
  'VAPID_SUBJECT=https://rk-grocery.pages.dev',
  `PUSH_WEBHOOK_SECRET=${randomBytes(24).toString('hex')}`,
  '',
  '# The public key also goes into Cloudflare Pages as VITE_VAPID_PUBLIC_KEY (it is safe to share).',
  `VITE_VAPID_PUBLIC_KEY=${vapidPublic}`,
  '',
]
writeFileSync(out, lines.join('\n'))
console.log('Wrote .env.push.local')
console.log(`Public key (safe to share): ${vapidPublic}`)
