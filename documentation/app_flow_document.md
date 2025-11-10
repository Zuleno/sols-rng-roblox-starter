# App Flow Document

## Onboarding and Sign-In/Sign-Up

When a new user first arrives at the companion website for Sol’s RNG, they land on the home page at `/`. The page briefly introduces the game and offers clear buttons for signing in or signing up. A first-time visitor clicks “Sign Up” to open a full-screen registration page. On the registration page, the user provides an email address, chooses a password, and confirms it. After submitting, Better Auth handles account creation and securely stores session information. A confirmation message appears, and the user is then redirected automatically to the dashboard at `/dashboard`. For returning users, clicking “Sign In” brings up a login form. They enter their email and password and press “Log In.” Better Auth validates the credentials, sets a session cookie, and redirects them to the dashboard. If a user forgets their password, they click “Forgot Password” on the sign-in form, enter their email, and receive a reset link. The link leads to a reset page where they choose a new password. Once reset, they can sign in normally. At any time after logging in, a “Log Out” button in the site header ends the session and returns the user to the home page.

## Main Dashboard or Home Page

After signing in, the user lands on the dashboard at `/dashboard`. The dashboard shows a site header with the game logo, navigation links, and a user avatar or name. A theme toggle for light or dark mode sits in the header. Below, a welcome message addresses the user by name. On the left side, a persistent navigation menu lists options such as Dashboard, Leaderboards, Profile, and Settings. The main area of the page displays the player’s key statistics, including total playtime, number of auras collected, and highest score. Each statistic appears in its own panel with a heading and a summary. Links under each panel guide the user to deeper views. To move between sections, the user clicks on any navigation item. For example, clicking “Leaderboards” opens `/leaderboard` and shows global and friend-only leaderboards. Clicking “Profile” goes to `/profile` to view personal details. The consistent header and sidebar ensure the user always has access to these core pages.

## Detailed Feature Flows and Page Transitions

### Player Dashboard Details

The dashboard at `/dashboard` is the hub for player information. When the page loads, a server-side request fetches the user’s data from the PostgreSQL database via Drizzle ORM. The fetched data populates the stats panels. If the user clicks on the “View Full Stats” button under any panel, they are taken to a dedicated page such as `/dashboard/stats` where they see a detailed breakdown of game sessions, inventory items, and achievements. The data updates in real time when the user refreshes the page.

### Leaderboard Interaction

On `/leaderboard`, the user sees an overall ranking table. By default, it displays all players. The user can switch to a friends-only view by clicking a toggle near the top. That action triggers a client-side request to an API route at `/api/game/leaderboard?friendsOnly=true`. The page updates to show only the user’s friends’ scores. Clicking on a player’s name opens a profile modal with their win counts and top achievements.

### Game API Integration

The internal API lives under `/api/game`. When the Roblox game needs to submit a score, it sends a POST request to `/api/game/leaderboard/submit` with the player’s Roblox user ID and score in JSON format. The API handler verifies the request using a pre-shared API key, then uses Drizzle ORM to insert or update the score in the database. If the request succeeds, the API returns a success message. The user on the website will see the updated score next time they visit `/leaderboard` or refresh the dashboard.

### Admin Panel Setup

Although not part of the initial release, the codebase supports adding an admin panel at `/admin`. When an administrator signs in and has the appropriate role, the “Admin” link appears in the sidebar. Clicking it leads to a secure page where moderators can view player lists, adjust game parameters like aura drop rates, or issue rewards. This page uses both server-side and client-side checks to ensure only authorized accounts can access it.

## Settings and Account Management

Users manage their personal details on the Settings page at `/settings`. Here they can change their display name, update their email address, or reset their password. Each section shows an inline form with the current value prefilled. After making changes, the user clicks “Save.” The form data is validated on the client with Zod schemas, then submitted to an API route at `/api/auth/account`. On success, a confirmation banner appears and the user is returned to the top of the Settings page. A separate toggle on this page controls light or dark mode preference. The preference is stored in local storage and applied immediately. From Settings, the user can always return to the dashboard or any other page using the navigation menu in the header.

## Error States and Alternate Paths

If a user attempts to sign in with invalid credentials, the sign-in form shows an inline error message under the password field explaining that the email or password is incorrect. If the password reset link is expired or invalid, the reset page displays a message prompting the user to request a new link. During any API request, if the network drops or the server returns an error, the front end displays a full-screen error boundary message saying “Something went wrong. Please try again.” A “Retry” button triggers the same request again. For pages that do not exist, such as an incorrect URL under `/dashboard/unknown`, a custom 404 page informs the user that the page could not be found and offers a link back to the dashboard. When the user tries to access a restricted route like `/admin` without the proper role, a 403 page explains they do not have permission and offers to return them to the dashboard.

## Conclusion and Overall App Journey

From the moment a user discovers the Sol’s RNG companion site, they enjoy a smooth signup process and secure login powered by Better Auth. Once authenticated, the dashboard serves as a central hub for real-time game stats, leaderboards, and personalized data. Users navigate effortlessly between their profile, detailed stats pages, and global or friends-only leaderboards. Settings give them control over their account and theme preferences. Behind the scenes, Next.js API routes and Drizzle ORM handle data updates from both the web interface and the Roblox game’s HTTP calls. In case of errors, clear messages guide the user back into the flow. Overall, this web application flows naturally from sign-up through daily gameplay support, ensuring players can track progress, compete on leaderboards, and manage their profiles with confidence.