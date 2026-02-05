# Security Reference (On-Demand Module)

Load this file when working on: Red Team (Step 4), security tasks, deploy checks, compliance.

---

## Red Team Attack Vectors

**Trigger**: Before PR merge for features involving user input, auth, authz, data processing, or external APIs.

**Execution method**: Playwright MCP (dynamic attack simulation) + GitHub MCP `search_code` (static pattern search for eval, innerHTML, exec, SQL concat) + Chrome DevTools MCP (runtime monitoring).

### Category 1 — Input Validation [ALWAYS]
- SQL injection: `' OR '1'='1`, UNION SELECT, DROP TABLE
- XSS: `<script>alert(1)</script>`, onerror handlers, SVG/IMG payloads
- Path traversal: `../../../etc/passwd`, `..%2f..%2f`
- Command injection: `; rm -rf /`, `$(whoami)`, `` `id` ``
- Integer overflow: MAX_INT+1, -1, 0, very large numbers
- Format string: `%s%s%s`, `${7*7}`, `{{7*7}}`
- Unicode: zero-width chars, RTL override, homoglyphs

### Category 2 — Auth/AuthZ [if Has Auth = yes]
- Unauthenticated access to protected endpoints
- IDOR: access other users' data by changing IDs
- Privilege escalation: normal user → admin actions
- Token manipulation: expired, tampered JWT, missing tokens
- Session fixation/hijacking
- RLS bypass: direct Supabase queries bypassing app layer
- CORS misconfiguration
- Password brute force: verify lockout after N failed attempts
- Password reset: one-time token, expiry, no reuse
- MFA bypass vectors (if MFA implemented)

### Category 3 — Business Logic [ALWAYS]
- Race conditions: double-submit, concurrent API calls
- Negative values: negative quantity/price/balance
- Boundary values: empty, null, undefined, NaN, Infinity
- Max length: >10KB strings in text fields
- State machine violations: skip/replay steps
- Pagination abuse: page=-1, limit=999999
- Mass assignment: send extra undeclared fields
- Rate limit verification: send N+1 requests

### Category 4 — Error & Info Disclosure [ALWAYS]
- Stack traces exposed to client?
- Internal paths/IPs in error messages?
- Debug endpoints in production?
- Verbose errors revealing DB schema?
- Source maps accessible?
- HTTP headers leaking server info?
- PII in logs: submit PII patterns, check logs

### Category 5 — Payment Security [if Has Payment = yes]
- Tokenization: card data never touches your server
- Amount manipulation: tamper with price in request
- Duplicate charge: rapid double-click pay
- Refund abuse: request refund > original amount
- Currency manipulation: change currency code

**Category 5 Stripe-specific tooling**: Chrome DevTools (network → verify Stripe.js sends card to Stripe API), Playwright (intercept checkout → modify price → verify rejection), Stripe MCP (list_charges → verify single charge), Stripe CLI (trigger events → test idempotency), GitHub MCP (search_code → no test keys in source).

**Severity**: Critical (RCE, auth bypass, data leak, payment tampering) → fix before merge. High (privilege escalation, IDOR, injection, duplicate charges) → fix before merge. Medium (info disclosure, missing rate limits) → fix or track. Low (minor header leaks) → track.

---

## GDPR Complete Compliance Checklist

Required if project serves EU users:

1. **Cookie consent with categories**: necessary / analytics (opt-in) / marketing (opt-in)
2. **Privacy policy**: accessible from every page
3. **Right to erasure (Art. 17)**: user can delete account + ALL data
4. **Right to data portability (Art. 20)**: export as JSON/CSV
5. **Data retention policy**: defined per data type, auto-delete expired
6. **Encryption at rest**: Supabase managed encryption
7. **Encryption in transit**: TLS, no mixed content
8. **Data Processing Agreements**: DPA with all processors (Supabase, Vercel, analytics)
9. **Data minimization**: only collect necessary data
10. **Consent withdrawal**: as easy as giving consent
11. **72-hour breach notification**: process in INCIDENT-RESPONSE.md

---

## Secret Rotation Strategy

| Secret Type | Rotation | Emergency |
|---|---|---|
| Supabase anon key | Quarterly | Immediate if leaked |
| Supabase service_role | Quarterly | Immediate; verify no client-side refs |
| JWT signing secret | 6 months | Immediate: invalidate all sessions |
| OAuth secrets | Annually | Per provider process |
| Stripe sk_live_ | Annually (or team change) | Roll in Dashboard (24h grace) |
| Stripe whsec_ | Annually (or endpoint change) | Roll + update env + redeploy |
| API keys (3rd party) | Per provider | Revoke + regenerate immediately |

Sprint Review SR-5 includes secret age check.

---

## HTTP Security Headers Checklist

| Header | Value | Purpose |
|---|---|---|
| Content-Security-Policy | `default-src 'self'; script-src 'self'` | Prevent XSS |
| Strict-Transport-Security | `max-age=63072000; includeSubDomains; preload` | Force HTTPS |
| X-Frame-Options | `DENY` or `SAMEORIGIN` | Prevent clickjacking |
| X-Content-Type-Options | `nosniff` | Prevent MIME sniffing |
| Referrer-Policy | `strict-origin-when-cross-origin` | Control referrer |
| Permissions-Policy | `camera=(), microphone=(), geolocation=()` | Restrict APIs |

Configure in `vercel.json` or `next.config.js`. Verify via Chrome DevTools MCP.

---

## Incident Response Plan

Document in `docs/INCIDENT-RESPONSE.md` before Production deploy:

1. **Discovery → Containment**: isolate systems, preserve logs before rollback
2. **Assessment**: scope (data, users, vector)
3. **Notification**: GDPR 72-hour (if applicable), user templates, regulatory contacts
4. **Remediation**: forced password reset, session invalidation, key rotation, redeploy
5. **Post-mortem**: root cause → ADR → preventive measures → update Red Team
