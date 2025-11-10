# Tech Stack Document for sols-rng-roblox-starter

This document explains, in everyday language, the technology choices behind the **sols-rng-roblox-starter** project. It lays out the tools and services used, why they were chosen, and how they work together to support a web companion site and backend API for a Roblox game like “Sol’s RNG.”

## 1. Frontend Technologies

The frontend is everything the player sees and interacts with in the browser. Here’s what we use and why:

- **Next.js (App Router)**
  • Provides a modern web framework built on React.  
  • Makes pages fast by pre-rendering content and splitting code automatically.  
  • Gives us a clear structure for pages and API routes.

- **React**
  • A library for building user interfaces in a modular way (using components).  
  • Lets us break the dashboard into reusable pieces (buttons, cards, tables).

- **TypeScript**
  • Adds “type checking” on top of JavaScript.  
  • Catches mistakes early (before you even run the code).  
  • Makes the code easier to read and maintain.

- **Tailwind CSS (v4)**
  • A utility-first CSS framework that gives us ready-made styling classes.  
  • Speeds up design by letting us build layouts directly in our markup.  
  • Keeps the CSS bundle small and performance high.

- **shadcn/ui**
  • A set of pre-built, customizable UI components (buttons, dialogs, form fields).  
  • Ensures a consistent look and feel across the site.  
  • Works seamlessly with Tailwind for quick theming.

- **Responsive Design & Theming**
  • Built-in dark mode and mobile-friendly layouts.  
  • Players get a smooth experience whether they’re on desktop or phone.

## 2. Backend Technologies

The backend handles data storage, business logic, and the API endpoints your Roblox game and the web dashboard talk to.

- **Next.js API Routes**  
  • Let us create HTTP endpoints (URLs) right alongside the frontend code.  
  • Serve as the bridge between the game’s scripts (`HttpService`) and our database.

- **Better Auth**  
  • A ready-made authentication solution for sign-up, sign-in, and session management.  
  • Can be extended later to link a player’s website account with their Roblox user ID.

- **PostgreSQL**  
  • A powerful, reliable relational database for storing structured game data (player stats, inventory, leaderboards).  
  • Handles large amounts of data and complex queries efficiently.

- **Drizzle ORM**  
  • A type-safe way to define database schemas and work with data.  
  • Catches mismatches between your code and database at compile time, reducing runtime errors.  
  • Makes queries and updates clear and easy to read.

- **(Future) Drizzle Kit**  
  • A migration tool to manage database changes over time.  
  • Ensures your production database stays in sync with your code’s schema.

## 3. Infrastructure and Deployment

How we set up, manage, and deliver the application in a consistent way:

- **Docker & Docker Compose**  
  • Containerize the app and database so that everyone on the team runs the same environment.  
  • Spin up the whole stack (app + database) with a single command.

- **pnpm**  
  • A fast, efficient package manager that saves disk space and speeds up installs.

- **Git & GitHub**  
  • Version control system to track changes, collaborate, and review code.  
  • Central repository for code and documentation.

- **Vercel**  
  • Hosting platform optimized for Next.js projects.  
  • Automatic deployments triggered by each push to the main branch.  
  • Built-in performance monitoring and analytics.

## 4. Third-Party Integrations

External services that add functionality without reinventing the wheel:

- **Better Auth**  
  • Handles user registration, login, logout, and session storage securely.  
  • Saves development time on rolling your own authentication.

- **Vercel Analytics** (optional)  
  • Monitor site performance and user traffic in real time.  
  • Identify slow pages and optimize accordingly.

- **Future Roblox OAuth**  
  • Plan to add “Login with Roblox” so web accounts can be linked directly to Roblox profiles.

## 5. Security and Performance Considerations

We’ve put measures in place to keep user data safe and the experience snappy:

Security
- **Authentication & Sessions**: Managed by Better Auth, ensuring passwords and sessions are handled securely.  
- **API Keys & Tokens**: Game-facing endpoints can require a secret key so only your Roblox server can submit scores.  
- **Environment Variables**: Sensitive data (database URLs, API keys) stored outside the code in secure config files.  
- **Data Validation**: (Recommended) Use a tool like Zod in API routes to check incoming data and prevent malicious input.

Performance
- **Server-Side Rendering (SSR)**: Next.js pre-renders pages where possible for faster load times.  
- **Code Splitting & Lazy Loading**: Only download the JavaScript needed for each page or component.  
- **Optimized CSS**: Tailwind builds only the classes you use, keeping the stylesheet small.  
- **Database Indexing**: Ensure frequent queries (like leaderboards) run quickly in PostgreSQL.

## 6. Conclusion and Overall Tech Stack Summary

sols-rng-roblox-starter combines a modern web framework (Next.js), strong typing (TypeScript), and fast styling (Tailwind CSS + shadcn/ui) for the frontend. On the backend, we rely on Next.js API routes, Better Auth, PostgreSQL, and Drizzle ORM to securely manage data and expose game-facing endpoints. Docker, pnpm, GitHub, and Vercel power our development workflow and deployments, giving us consistency and scalability.

This stack aligns perfectly with the goals of a Roblox companion site:

- **Fast Setup**: A complete boilerplate so you can focus on your game’s Lua scripts.  
- **Type Safety & Reliability**: Compile-time checks minimize bugs.  
- **Scalability**: A containerized, fully managed deployment pipeline handles growth seamlessly.  
- **Extensibility**: Clear separation between frontend, API, and database makes it easy to add new game features.

With this foundation, building leaderboards, player dashboards, and admin panels for Sol’s RNG becomes straightforward—letting you spend more time on gameplay and less time on infrastructure.