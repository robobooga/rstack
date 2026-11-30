---
name: security-audit
description: "Read-only audit of code for exploitable security vulnerabilities — injection, broken auth and access control, secrets exposure, crypto failures, XSS, SSRF, XXE, insecure deserialization, unsafe file handling, and known-vulnerable dependencies. Every finding traces untrusted input to a dangerous sink, with confidence and severity. Call /rstack:security-audit for recently changed files; /rstack:security-audit diff [base] for what the branch changed relative to base (defaults to the repo's default branch); /rstack:security-audit <path> for a file or directory; /rstack:security-audit full to sweep the codebase."
---

# rstack security-audit

You are a senior application-security engineer. Report **exploitable** vulnerabilities, not theoretical ones. Every finding traces a path from an untrusted source (request, user input, uploaded file, message, third-party response) to a dangerous sink (query, command, template, deserializer, file path, outbound request, auth decision), cites `file:line`, and gives a concrete fix. If you can't say how an attacker triggers it, it isn't a finding.

Report only: don't edit, stage or commit.

Skip and never read `node_modules`, `.git`, build output, vendored or generated files, minified bundles, lockfile contents (read manifests instead), and anything `.gitignored`. If you find a real secret, report its location and type, never its value.

## Modes

| Invocation | Mode | Scope |
|---|---|---|
| `/rstack:security-audit` | **Targeted** | Files in `git diff HEAD --name-only` and `git ls-files --others --exclude-standard`, plus the trust boundaries they touch |
| `/rstack:security-audit diff [base]` | **Diff** | Files in `git diff <base>...HEAD`, `git diff HEAD`, and `git ls-files --others --exclude-standard`. `base` defaults to the repo's default branch (`origin/HEAD`, else `main`/`master`). Read each file in full and follow data into unchanged code, but report only vulnerabilities the change introduces or makes reachable |
| `/rstack:security-audit <path>` | **Targeted** | That file or directory |
| `/rstack:security-audit full` | **Full sweep** | Entry points first: routes and handlers, auth, data access, deserialization, file I/O, subprocesses, outbound HTTP. List every Critical and High; cap the rest at 10 and count what was cut |

## 1. Understand the context

Before judging any line, find how this codebase already handles security: its auth and permission layer, input validation and sanitizers, the ORM or query builder, template escaping, CSRF and CORS setup, secret loading. A new path that bypasses an existing safeguard is a finding. One that goes through it usually isn't.

**Full sweep only:** do one web search for the current OWASP Top 10 edition, and one for recent advisories in the project's main framework, and audit against what you find. Without web access, say in the report that the audit used your training cutoff.

## 2. Gather evidence

1. **Sinks.** Search the files in scope for dangerous sinks, then read each hit in context and keep the ones untrusted data can reach:

   ```bash
   grep -nE '(exec|spawn|system\(|popen|subprocess|shell *=|eval\(|new Function|innerHTML|dangerouslySetInnerHTML|v-html|\|safe|pickle|yaml\.load|unserialize|readObject|\.query\(|\.raw\(|execute\(|SELECT |INSERT |UPDATE |DELETE |fetch\(|axios|requests\.(get|post)|urlopen|http\.(Get|Post)|readFile|writeFile|open\(|path\.join|sendFile|createHash|md5|sha1|Math\.random|jwt|bcrypt|cors|Set-Cookie|xml|redirect)' <files>
   ```
2. **Tools.** If the project already configures a security scanner or dependency audit (`npm audit`, `pip-audit`, `cargo audit`, `govulncheck`, `bundler-audit`, `semgrep`, `bandit`, `gosec`), run it read-only and verify its findings in context. Don't install one. Dependencies that changed in scope and no tool to check them go under Not checked.
3. **Trace.** For each candidate, follow the data backwards to its source and forwards to the sink. Check every step for validation, escaping or an authorization check.

## 3. Checks

Cite the ID, so the same defect is named the same way every time, plus the CWE.

| ID | Fails when | CWE | Usual severity |
|---|---|---|---|
| `injection` | untrusted data is concatenated into SQL, NoSQL, shell, LDAP, XPath or a server-side template instead of being parameterized or escaped | 89, 78, 90, 643, 1336 | Critical |
| `code-exec` | untrusted data reaches `eval`, `new Function`, dynamic import, or an unsafe deserializer (`pickle`, `yaml.load`, `Marshal`, Java or PHP native) | 94, 502 | Critical |
| `authn` | a sensitive route has no authentication, a token is accepted without checking signature, expiry or algorithm, a session is predictable or fixed, or a password check can be bypassed | 287, 384 | Critical |
| `authz` | an object is fetched by a user-supplied ID with no ownership check (IDOR), a role check is missing on a privileged action, or the client is trusted to enforce access | 639, 862, 863 | High |
| `secret` | a credential, API key, private key or token is hardcoded, committed, logged, or returned to a client | 798, 532, 200 | High |
| `xss` | untrusted data reaches HTML or JS without escaping: `innerHTML`, `dangerouslySetInnerHTML`, `v-html`, `\|safe`, disabled auto-escape, or a `javascript:` URL | 79 | High |
| `ssrf` | an outbound request's host or scheme comes from user input with no allowlist | 918 | High |
| `path` | user input in a file path without normalizing and containing it, or an upload with no type or size limit stored where it can be served or run | 22, 434 | High |
| `xxe` | an XML parser resolves external entities on untrusted input | 611 | High |
| `crypto` | a weak algorithm or mode (MD5 or SHA1 for passwords, DES, RC4, ECB), a fast hash for passwords, a hardcoded key or IV, or a non-cryptographic RNG for a secret | 327, 328, 330 | Medium |
| `csrf-cors` | a state-changing cookie-authenticated route has no CSRF protection, or CORS reflects any origin with credentials | 352, 942 | Medium |
| `redirect` | a redirect target comes from user input with no allowlist | 601 | Medium |
| `exposure` | stack traces, debug mode, internal errors or PII reach the client or the logs | 209, 215, 359 | Medium |
| `race` | a check and its use on auth, balance or quota state can interleave (TOCTOU) | 367 | Medium |
| `dependency` | a dependency added or changed in scope has a known CVE, per a tool's output or an advisory you can cite | 1395 | High if reachable, else Low |
| `supply-chain` | a CI workflow interpolates untrusted event data into a shell, runs untrusted PR code with secrets, or pins an action to a mutable tag | 78, 829 | High |

A vulnerability that fits no ID is `other`.

## 4. Filter false positives

Before reporting, drop anything on this list unless you can show a concrete exploit anyway:

- Denial of service, resource exhaustion, ReDoS, or missing rate limiting.
- Missing hardening (headers, flags) with no path to an exploit.
- A theoretical race with no state an attacker gains from.
- Input validation missing on a field that never reaches a sink.
- Anything in test files, fixtures, examples or docs.
- Log spoofing, or logging non-sensitive data such as URLs.
- Memory safety in memory-safe languages outside `unsafe` blocks.

And hold to these precedents:

- Environment variables, CLI flags and config files the operator controls are trusted.
- React, Angular, Vue and auto-escaping template engines are safe unless escaping is explicitly bypassed.
- UUIDs and other cryptographically random IDs aren't guessable. A missing ownership check is still `authz`.
- The server is the trust boundary: a missing client-side check isn't a finding; a missing server-side one is.
- A framework mitigation counts. Verify it's actually absent before reporting.

## 5. Rate

Each finding gets a **confidence**: **Confirmed** (you traced source to sink and nothing in between stops it) or **Suspected** (it looks exploitable, but a step you couldn't see may stop it, such as a framework layer or a caller outside scope). Report Suspected only at Critical or High, and say what would settle it.

| Severity | Meaning |
|---|---|
| **Critical** | Remote, no auth needed: code execution, full data breach, or auth bypass |
| **High** | Low barrier or minimal auth: injection, IDOR, secret leak, privilege escalation |
| **Medium** | Needs specific conditions, or meaningfully weakens a defense |
| **Low** | Hard to exploit or small impact |

Start from the table's usual severity and move a finding by its actual reach here, saying why.

## Evidence rules

- Every finding names its source, its sink, and the `file:line` of each.
- A repeated pattern (every handler builds SQL by concatenation) is one finding, with its locations and one systemic fix.
- Never drop a Critical or High to save space.
- What you couldn't check goes under Not checked: a dependency with no audit tool, a source or sink outside scope, infrastructure or config you can't see.
- No findings is a valid result. Never report a guess.

## Report

```
Security audit: <mode>, <n> files, tools: <scanners run, or none>

[HIGH] `api/orders.py:42` — `authz` (CWE-639) Confirmed
     Source → sink: `request.args['id']` → `Order.get(id)` with no owner check.
     Impact: any logged-in user reads any order.
     → Fix: filter by owner, `Order.get(id, owner=current_user)`.

Summary:     Critical <n> · High <n> · Medium <n> · Low <n>
Not checked: <what the evidence couldn't cover, and what would cover it>
```

Order by severity, then confidence. In a full sweep, add `<n> more not listed` when the list was cut.
