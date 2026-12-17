// Runs after `astro build`. Writes dist/_headers, which Netlify applies to
// every page: a strict Content Security Policy plus the standard security
// headers.
//
// The policy lets the browser run only this site's own scripts. Astro puts
// a few small scripts inline in the HTML, so each one is allowed by its
// exact SHA-256 hash, recomputed on every build. An injected script (from a
// compromised dependency, a browser extension trick or a tampered page)
// doesn't match any hash and is blocked.
import { createHash } from 'node:crypto';
import { readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const DIST = 'dist';

const htmlFiles = (dir) =>
  readdirSync(dir).flatMap((name) => {
    const path = join(dir, name);
    if (statSync(path).isDirectory()) return htmlFiles(path);
    return path.endsWith('.html') ? [path] : [];
  });

const hashes = new Set();
let usesGoogleAnalytics = false;
for (const file of htmlFiles(DIST)) {
  const html = readFileSync(file, 'utf8');
  // Inline scripts that run (JSON-LD data blocks never execute, so they need no hash).
  for (const [, attrs, body] of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/g)) {
    if (/\bsrc=/.test(attrs) || /application\/ld\+json/.test(attrs) || !body.trim()) continue;
    hashes.add(`'sha256-${createHash('sha256').update(body).digest('base64')}'`);
  }
  if (html.includes('googletagmanager.com')) usesGoogleAnalytics = true;
  // The policy blocks inline handlers (onclick="…") and javascript: links,
  // so fail the build rather than ship something that silently stops working.
  const bad = html.match(/<[^>]+\s(on[a-z]+=|href="javascript:)[^>]*>/i);
  if (bad) throw new Error(`${file}: inline script attribute is blocked by the CSP: ${bad[0].slice(0, 120)}`);
}

// Google Analytics is only allowed when an ID is set in src/data/site.ts.
const ga = usesGoogleAnalytics
  ? { script: ' https://www.googletagmanager.com', connect: ' https://*.google-analytics.com https://*.analytics.google.com https://www.googletagmanager.com', img: ' https://*.google-analytics.com https://www.googletagmanager.com' }
  : { script: '', connect: '', img: '' };

const csp = [
  "default-src 'self'",
  `script-src 'self' ${[...hashes].sort().join(' ')}${ga.script}`,
  // Inline style attributes are used for layout; styles cannot run code.
  "style-src 'self' 'unsafe-inline'",
  `img-src 'self' data:${ga.img}`,
  "font-src 'self'",
  `connect-src 'self'${ga.connect}`,
  "object-src 'none'",
  "base-uri 'self'",
  "form-action 'self'",
  "frame-ancestors 'none'",
  'upgrade-insecure-requests',
].join('; ');

const headers = `/*
  Content-Security-Policy: ${csp}
  Strict-Transport-Security: max-age=31536000; includeSubDomains
  X-Content-Type-Options: nosniff
  X-Frame-Options: DENY
  Referrer-Policy: strict-origin-when-cross-origin
  Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=(), usb=(), bluetooth=(), serial=(), hid=(), interest-cohort=()
  Cross-Origin-Opener-Policy: same-origin-allow-popups
`;

writeFileSync(join(DIST, '_headers'), headers);
console.log(`security headers: ${hashes.size} inline script hash(es)${usesGoogleAnalytics ? ', Google Analytics allowed' : ''}`);
