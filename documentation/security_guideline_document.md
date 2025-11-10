# Security Guidelines for sols-rng-roblox-starter

This document provides a comprehensive set of security best practices tailored to the `sols-rng-roblox-starter` full-stack template. It covers the design, implementation, and deployment phases, ensuring that your companion website, player dashboard, and backend API for the Roblox game adhere to industry-standard security principles.

---

## 1. Security by Design

•  Embed security reviews into every feature planning session (authentication, new API routes, database schemas).  
•  Perform threat modeling for each new endpoint (e.g., `/api/game/…`) and data flow between Roblox `HttpService` and Next.js API routes.  
•  Maintain a security checklist for pull requests, verifying input validation, output encoding, and dependency updates.

---

## 2. Authentication & Access Control

### 2.1 Web User Authentication

•  Use Better Auth’s strongest hashing algorithm (bcrypt or Argon2) with unique salts for storing passwords.  
•  Enforce a strong password policy: minimum length 10, mixed case, digits, and special characters.  
•  Implement account lockout or rate-limited retries after repeated failed sign-in attempts.

### 2.2 Session Management

•  Issue cryptographically secure session tokens; store them in HTTP-Only, Secure, SameSite=Strict cookies.  
•  Enforce both idle and absolute session timeouts (e.g., 15 minutes idle, 8 hours absolute).  
•  On logout or password change, invalidate server-side sessions immediately.

### 2.3 Game API Authentication

•  Require an API key or HMAC signature on all game-facing endpoints (e.g., `/api/game/leaderboard/submit`).  
•  Store API secrets outside source code (e.g., AWS Secrets Manager, Vault) and rotate them periodically.  
•  Implement role-based access control (RBAC) for admin routes (`/admin/...`), ensuring only authorized web users or service accounts can access management features.

---

## 3. Input Handling & Processing

### 3.1 Input Validation

•  Use a schema-validation library (e.g., Zod) in every API route to enforce types, ranges, and formats on incoming JSON payloads.  
•  Reject or sanitize unexpected fields and ensure numeric IDs (e.g., `robloxId`) fall within allowable ranges.

### 3.2 Prevent Injection Attacks

•  Leverage Drizzle ORM’s parameterized queries exclusively—never concatenate raw SQL.  
•  For any raw queries, use prepared statements and escape all user-supplied data.

### 3.3 Output Encoding

•  In React templates, sanitize and encode all dynamic content to mitigate XSS.  
•  Apply a strict Content Security Policy (CSP) in `next.config.js` or HTTP headers to restrict script sources.

---

## 4. Data Protection & Privacy

### 4.1 Encryption & Secret Management

•  Enforce TLS 1.2+ for all client/server and game/server communications.  
•  Encrypt sensitive columns at rest when necessary (e.g., PII) using AES-256 or a managed database encryption feature.  
•  Store all application secrets (DB credentials, API keys) in a secrets manager; local development may use `.env.local` but never commit it.

### 4.2 Logging & Error Handling

•  Sanitize logs to avoid leaking PII or sensitive tokens.  
•  Return generic error messages to clients; log detailed stack traces only to secure, access-controlled logs (e.g., CloudWatch, Elasticsearch).

---

## 5. API & Service Security

•  Enforce HTTPS by redirecting all HTTP traffic to HTTPS and setting HSTS headers.  
•  Implement rate limiting and IP-based throttling on game API endpoints to defend against DoS and brute-force attacks.  
•  Configure CORS to allow only trusted origins (e.g., your game domain, admin domain).  
•  Version your API (`/api/v1/game/...`) and deprecate old versions securely.

---

## 6. Web Application Security Hygiene

•  Enable anti-CSRF protection on all state-changing forms using synchronizer tokens or Next.js built-in CSRF protection.  
•  Hardening security headers:  
  - `Strict-Transport-Security: max-age=63072000; includeSubDomains; preload`  
  - `X-Content-Type-Options: nosniff`  
  - `X-Frame-Options: DENY` or CSP `frame-ancestors 'none'`  
  - `Referrer-Policy: no-referrer-when-downgrade`  
•  Serve cookies with `HttpOnly`, `Secure`, and `SameSite=Strict` flags.  
•  Use Subresource Integrity (SRI) hashes for any third-party scripts or styles loaded via CDNs.

---

## 7. Infrastructure & Configuration Management

•  Harden your Docker images by using minimal base images (e.g., `node:alpine`) and dropping unnecessary Linux capabilities.  
•  Ensure `docker-compose.yaml` does not expose PostgreSQL outside the Docker network.  
•  Disable debug or verbose logging in production builds.  
•  Regularly update your OS, container runtimes, Next.js, React, Drizzle ORM, and other dependencies to their latest patched versions.

---

## 8. Dependency Management

•  Use a lockfile (`pnpm-lock.yaml`) to pin dependency versions and maintain reproducible builds.  
•  Integrate an automated SCA tool (e.g., Dependabot, Snyk) to detect and fix vulnerable packages.  
•  Audit and remove unused dependencies to reduce the attack surface.

---

## 9. Secure Development & Operations

•  Include security checks in your CI pipeline: linting, type checks, automated tests, SAST, and SCA scans.  
•  Enforce code reviews with a security checklist before merging any pull request.  
•  Document your security policies, runbooks, and incident response procedures for the team.

---

Adhering to these guidelines will help you build and maintain a secure, resilient, and trustworthy companion site and API for your Roblox game. Flag any uncertainties or unusual requirements for a deeper security review.