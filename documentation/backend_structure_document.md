# Backend Structure Document

This document provides an easy-to-understand overview of the backend setup for the `sols-rng-roblox-starter` project. It covers the architecture, database, APIs, hosting, infrastructure, security, monitoring, and maintenance.

## 1. Backend Architecture

The backend is built with Next.js API routes and TypeScript, following an API-first, modular design pattern. Here’s how it’s organized:

- **Next.js API Routes**: Each HTTP endpoint is defined in the `app/api` folder. This keeps your routes close to your frontend code and leverages serverless functions when deployed.
- **Modular Separation**:
  - `/app`: Frontend pages and components
  - `/app/api`: Backend endpoints
  - `/db`: Database connection and schema definitions
  - `/lib`: Shared utilities (for example, authentication setup)
- **Design Patterns**:
  - **API-First**: The backend serves data via HTTP endpoints, decoupling frontend and game scripts.
  - **Type-Safe Data Layer**: Drizzle ORM ensures your queries match your database schema at compile time.

How this supports:  
- **Scalability**: Serverless API functions (for example on Vercel) automatically scale with traffic.  
- **Maintainability**: Clear folder structure and strong typing make it easy to locate and update code.  
- **Performance**: Next.js serverless functions run close to users, reducing latency.

## 2. Database Management

We use PostgreSQL, a reliable relational database, combined with Drizzle ORM for type-safe data access.

Tech stack:
- PostgreSQL (SQL database)
- Drizzle ORM (type-safe query builder)
- Docker Compose (local database setup)

Data practices:
- **Structured Tables**: Each game concept (players, leaderboards, items) has its own table.  
- **Connection Pooling**: Managed by Drizzle to optimize database connections.  
- **Migrations**: Drizzle Kit (recommended) can version and apply schema changes safely.

## 3. Database Schema

Here’s a human-friendly overview of the key tables, followed by SQL definitions.

Human-Readable Schema:
- **users**: Stores website accounts (email, password hash)  
- **players**: Links a web user to a Roblox user ID  
- **auras**: Defines collectible items with names and drop rates  
- **inventories**: Tracks which player owns which auras and how many  
- **leaderboards**: Records player stats for various metrics

SQL Schema (PostgreSQL):

```sql
-- Users table for website accounts
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Players table linking users to Roblox IDs
CREATE TABLE players (
  id SERIAL PRIMARY KEY,
  user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
  roblox_id BIGINT UNIQUE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Auras table defining collectible items
CREATE TABLE auras (
  id SERIAL PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  drop_rate FLOAT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Inventories linking players to auras
CREATE TABLE inventories (
  id SERIAL PRIMARY KEY,
  player_id INTEGER REFERENCES players(id) ON DELETE CASCADE,
  aura_id INTEGER REFERENCES auras(id) ON DELETE CASCADE,
  quantity INTEGER DEFAULT 1,
  acquired_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Leaderboards for various statistics
CREATE TABLE leaderboards (
  id SERIAL PRIMARY KEY,
  stat_name TEXT NOT NULL,
  player_id INTEGER REFERENCES players(id) ON DELETE CASCADE,
  value INTEGER NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```  

## 4. API Design and Endpoints

We follow a RESTful approach using Next.js API routes. Each endpoint lives under `app/api`.

Key endpoints:
- **Authentication**  
  - `POST /api/auth/signup` — Create a new web user account  
  - `POST /api/auth/login` — Sign in and receive a session cookie
- **Game Integration**  
  - `POST /api/game/player/[robloxId]/sync` — Save or update a player’s data  
  - `GET  /api/game/player/[robloxId]` — Fetch player data when they join  
  - `POST /api/game/leaderboard/submit` — Submit a new score or stat  
  - `GET  /api/game/leaderboard/[statName]` — Retrieve top scores for a stat
- **Dashboard Data**  
  - `GET /api/dashboard/inventory` — List the logged-in user’s items  
  - `GET /api/dashboard/leaderboard` — Show public leaderboard on the website

How they work together: The Roblox game calls the game integration endpoints using `HttpService`. The website frontend calls the dashboard endpoints to display data to users.

## 5. Hosting Solutions

We recommend a combination of serverless hosting for the Next.js app and a managed database service.

- **Next.js App**: Vercel (serverless functions + global CDN)
  - **Benefits**: Automatic scaling, zero-config HTTPS, built-in CDN for static assets
- **PostgreSQL Database**: AWS RDS / Heroku Postgres / Supabase
  - **Benefits**: Automated backups, high availability, easy vertical/horizontal scaling
- **Local Development**: Docker Compose (app + Postgres)
  - Spin up with `docker-compose up` for a consistent dev environment

## 6. Infrastructure Components

- **Content Delivery Network (CDN)**
  - Provided by Vercel for static files and Next.js edge caching
- **Load Balancing**
  - Built into the serverless platform (no custom load balancer needed)
- **Caching**
  - **In-memory**: Node.js serverless functions cache small data in runtime memory
  - **External** (optional): Redis for session data or frequent leaderboard queries
- **Containerization**
  - Docker images simplify local testing and CI pipelines

All components work together to ensure fast, reliable delivery of both webpages and API responses, while scaling transparently under load.

## 7. Security Measures

- **Authentication & Authorization**  
  - Better Auth for website user flows (sign-up, login, sessions)  
  - API keys or signed tokens for game-facing endpoints to prevent unauthorized calls
- **Data Encryption**  
  - HTTPS everywhere (Vercel provides TLS by default)  
  - Encryption at rest and in transit for the database (managed by RDS/Supabase)
- **Input Validation**  
  - Use libraries like Zod in API routes to validate incoming payloads
- **Environment Variables**  
  - Secrets (database URL, auth keys) stored outside of code, injected at runtime
- **Least Privilege**  
  - Database users limited to only the necessary schemas and tables

These measures safeguard user data and help meet common regulatory requirements.

## 8. Monitoring and Maintenance

- **Error Tracking**
  - Sentry or LogRocket for capturing runtime exceptions in API routes
- **Performance Monitoring**
  - Vercel Analytics for edge function metrics  
  - pgMonitor or built-in RDS metrics for database health
- **Logging**
  - Structured logs from API routes (JSON format) sent to a log management service (e.g., Datadog, Logflare)
- **Maintenance**
  - Automated database backups and retention policies
  - Scheduled migrations with Drizzle Kit to apply schema updates safely
  - CI/CD workflows (GitHub Actions) that run tests and linters before deployment

Regular monitoring and proactive maintenance ensure a stable, performant backend.

## 9. Conclusion and Overall Backend Summary

The `sols-rng-roblox-starter` backend is a modern, API-first system built with Next.js, TypeScript, PostgreSQL, and Drizzle ORM. It:

- Separates concerns clearly between web UI and game integration
- Leverages serverless functions for auto-scaling and low maintenance
- Employs a strong, type-safe database layer to reduce bugs and simplify development
- Uses a proven hosting stack (Vercel + managed Postgres) for reliability and ease of use
- Implements robust security, monitoring, and maintenance practices

This setup aligns with the goals of rapidly delivering a companion website and a secure game API for your Roblox title. It’s a solid foundation you can extend with new endpoints, an admin panel, or real-time features, all while maintaining performance and security.