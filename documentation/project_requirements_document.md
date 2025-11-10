# Project Requirements Document: sols-rng-roblox-starter

## 1. Project Overview

**sols-rng-roblox-starter** is a ready-to-use full-stack web application template built with Next.js, TypeScript, and a modern toolchain. It’s designed as the web companion for a Roblox game—providing user authentication, a player dashboard, leaderboards, and a backend API. By delivering this boilerplate, game developers can skip hours of setup and focus on the in-game experience, while still having a production-ready website and API at their fingertips.

The main purpose is to bridge your Roblox game with an off-game web platform that handles persistent player data, global leaderboards, and admin controls. Success is measured by how quickly a developer can spin up the stack, securely authenticate users, store and retrieve game stats via HTTP requests, and deploy the solution without manual configuration. Key objectives include: secure sign-in/sign-up flows, type-safe database interactions, responsive UI, and seamless game-to-web data exchange.

## 2. In-Scope vs. Out-of-Scope

### In-Scope (Version 1)
- Next.js application with App Router and TypeScript setup
- User authentication (sign-up, sign-in, session management) via Better Auth
- PostgreSQL database integration with Drizzle ORM for schema and queries
- Basic player dashboard layout (stats, achievements placeholder)
- API routes under `/app/api/game/*` to receive and serve game data
- Responsive UI components using Tailwind CSS and `shadcn/ui`
- Dark mode toggle and theming support
- Docker and Docker Compose configuration for local dev environment
- Deployment readiness (Vercel optimization, environment variables)

### Out-of-Scope (Later Phases)
- In-game Lua scripts or direct Roblox DataStore integration (template only)
- Full admin panel (only placeholders and folder structure provided)
- OAuth with Roblox for web account linking (mentioned but not implemented)
- Automated database migrations (Drizzle Kit not configured by default)
- Comprehensive automated tests (unit/integration tests to be added)
- Advanced analytics or reporting dashboards

## 3. User Flow

When a player visits the companion website, they land on a clean homepage with a header bar containing navigation links and login/sign-up buttons. A new user clicks **Sign Up** to register with email and password. Once they confirm their email (if configured), they are redirected to the **Dashboard**. The dashboard welcomes them by name and shows placeholder cards for their game stats, achievements, and inventory.

After playing the Roblox game, a script sends the player’s new score or data to the backend API (e.g., `POST /api/game/leaderboard/submit`). The next time the player refreshes the dashboard or visits the **Leaderboards** page, the updated information appears, pulled directly from the PostgreSQL database. An authenticated user can also toggle dark mode and log out securely from any screen.

## 4. Core Features

- **Authentication Module**: Email/password sign-up, sign-in, session cookies, and protected routes.  
- **User Dashboard**: Placeholder UI to display player stats, achievements, and collected items.  
- **API Routes**: Endpoints for game data: score submission, player data fetch, leaderboard queries.  
- **Database Layer**: Type-safe Drizzle ORM schemas for `users`, `players`, `leaderboards`, `inventory`.  
- **Responsive UI**: Tailwind CSS + `shadcn/ui` components with dark mode support.  
- **Containerization**: Dockerfile and docker-compose for local dev (app + PostgreSQL).  
- **Deployment Configuration**: Environment variables, build scripts, Vercel optimization.  

## 5. Tech Stack & Tools

- Frontend: Next.js (App Router), React, TypeScript  
- Styling: Tailwind CSS v4, `shadcn/ui`  
- Backend/API: Next.js API Routes  
- Database: PostgreSQL  
- ORM: Drizzle ORM  
- Auth: Better Auth (NextAuth-style session management)  
- Containerization: Docker, Docker Compose  
- Package Manager: pnpm  
- Deployment: Vercel (recommended)  
- IDE & Plugins: VS Code, optional Windsurf for AI code completions, Cursor for in-editor navigation

## 6. Non-Functional Requirements

- **Performance**:  API responses < 200ms under normal load; pages should hydrate in < 1s on 3G.  
- **Security**: HTTPS only; secure session cookies (HttpOnly, SameSite); input validation with a library like Zod.  
- **Scalability**: Support horizontal scaling (stateless Next.js servers, managed Postgres).  
- **Reliability**: 99.9% uptime SLA on deployed environment.  
- **Usability**: Mobile-first responsive design, accessible components (ARIA labels, color contrast).  
- **Maintainability**: TypeScript everywhere, modular file structure, consistent coding style (Prettier, ESLint).

## 7. Constraints & Assumptions

- **Roblox Integration**: Assumes game scripts will use `HttpService` to call provided API URLs.  
- **Auth Extension**: Current auth only covers web; linking with Roblox OAuth is future work.  
- **Hosting**: Assumes hosting on Vercel or equivalent supporting Next.js.  
- **Environment**: Developer has Docker and pnpm installed locally.  
- **Data Volume**: Initial design targets small to medium user base (<50K users). Larger scale may require caching or read replicas.

## 8. Known Issues & Potential Pitfalls

- **API Rate Limits**: Roblox servers impose call limits on `HttpService`. Mitigation: batch requests or implement server-side caching/queueing.  
- **Schema Migrations**: DrizzleKit isn’t set up by default. Mitigation: add migration scripts early to avoid manual DB drift.  
- **Authentication Gaps**: No API key or token protection on game endpoints. Mitigation: add an API key header check or JWT signing for game calls.  
- **Data Consistency**: Syncing between Roblox DataStores and Postgres can conflict. Mitigation: define a clear sync strategy, perhaps using cron jobs or server-side reconciliation.  
- **CORS and CSRF**: Ensure Next.js API routes have proper CORS settings if called from multiple domains, and CSRF protection for web forms.

---
This document lays out the complete scope, user flow, core features, and technical foundation for the **sols-rng-roblox-starter** project. It is designed to serve as the single source of truth for any AI-driven code generation, architecture planning, and subsequent technical guides.