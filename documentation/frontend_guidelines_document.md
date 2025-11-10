# Frontend Guideline Document for sols-rng-roblox-starter

This document explains how the frontend of the `sols-rng-roblox-starter` project is built, why certain choices were made, and how to maintain and extend it. You don’t need a deep technical background—just a general understanding of web projects.

## 1. Frontend Architecture

### Overview
- Framework: Next.js (App Router) 
- Language: TypeScript
- UI Library: React
- Styling: Tailwind CSS v4 + `shadcn/ui`

### How It Fits Together
1. **Next.js App Router** handles pages and API routes in the same codebase. This means your website and backend endpoints live together under the `/app` folder. 
2. **React components** power the interactive parts of the UI (dashboard, leaderboards, forms). 
3. **TypeScript** ensures that components, data fetching, and API calls all match expected shapes, reducing runtime bugs. 
4. **Tailwind CSS + shadcn/ui** provides a utility-first styling approach plus a set of prebuilt, accessible UI components. 
5. **Better Auth** (on the backend) manages user sessions and protects pages that require sign-in. 

### Scalability, Maintainability, Performance
- **Scalability**: As you add features, you simply drop new routes under `/app` or create new API endpoints under `/app/api`. 
- **Maintainability**: Clear folder structure (`/components`, `/app`, `/db`, `/lib`) keeps UI, logic, and data models separate. Strong typing catches many mistakes during development. 
- **Performance**: Next.js pre-renders pages where possible, and code splitting means users only download the JS they need.

## 2. Design Principles

1. **Usability**: Every page and component is built with clear labels, consistent spacing, and predictable interactions. Prebuilt patterns in `shadcn/ui` follow accessible design out of the box.  
2. **Accessibility**: All interactive elements include proper ARIA roles and keyboard support. Color contrast follows WCAG guidelines.  
3. **Responsiveness**: The UI adapts to mobile, tablet, and desktop using Tailwind’s responsive utilities (`sm:`, `md:`, `lg:`).  
4. **Consistency**: Shared styles, colors, and typography ensure a unified look. Components come from the same design system, so buttons, cards, and forms behave similarly.

## 3. Styling and Theming

### Styling Approach
- **Utility-First CSS**: Tailwind CSS lets you compose small utility classes (e.g., `bg-primary text-white px-4 py-2`) directly in your JSX. This avoids large custom CSS files and speeds up development.  
- **Prebuilt Components**: `shadcn/ui` adds a layer of ready-made React components (modals, dropdowns, navigations) that already integrate with Tailwind.

### Theming
- **Light & Dark Mode**: Built-in Tailwind support toggles the `dark` class on the `<html>` element. CSS variables hold key colors, so switching themes updates the entire UI.  
- **Consistent Look & Feel**: Define primary, secondary, and neutral colors in `tailwind.config.js`. All components reference these tokens.

### Style Guide
- **Visual Style**: Modern flat design with subtle shadows and rounded corners (border-radius: `0.5rem`).  
- **Glassmorphism**: Sparingly used on modals or overlays—semi-transparent backgrounds with a light blur effect (`backdrop-filter: blur(10px)`).  

### Color Palette
- Primary: `#4F46E5` (indigo-600)  
- Secondary: `#10B981` (emerald-500)  
- Accent: `#F59E0B` (amber-500)  
- Neutral Light: `#F3F4F6` (gray-100)  
- Neutral Dark: `#1F2937` (gray-800)  
- Text Primary: `#111827` (gray-900)  
- Text Secondary: `#6B7280` (gray-500)

### Typography
- Font Family: `Inter`, with fallbacks `system-ui, -apple-system, BlinkMacSystemFont`.  
- Headings: Bold, 1.25–2rem depending on level.  
- Body: Normal weight, 1rem.

## 4. Component Structure

- **/components**: Holds all reusable UI pieces (buttons, cards, headers).  
- **/app**: Contains page-level components and route-specific layouts.  
- **Atomic Approach**: Follow a simple pattern—each component folder has an `index.tsx` and an optional `styles.ts` if extra styling is needed.  

### Why Component-Based Architecture Matters
- **Reusability**: Write once, use many times. For example, a `Button` component you style in one place appears consistently across your app.  
- **Testability**: Smaller, isolated components are easier to test and debug.  
- **Team Collaboration**: Designers and developers can agree on a component library, speeding up handoffs.

## 5. State Management

- **Local State**: React’s `useState` and `useReducer` handle component-specific UI state (e.g., form inputs, toggle menus).  
- **Global State**: Use React Context sparingly for shared data (e.g., theme mode). For data fetching and caching (dashboard stats, leaderboard entries), use Next.js `fetch` hooks in server components or libraries like SWR/React Query if you need client-side revalidation.  
- **Authentication State**: Better Auth stores sessions server-side and passes a session object to pages/components via Next.js middleware or React context.

## 6. Routing and Navigation

- **Next.js App Router**:  
  - **File-based routing**: Any folder under `/app` with a `page.tsx` becomes a route (`/app/dashboard/page.tsx` → `/dashboard`).  
  - **Layouts**: Shared UI (header, footer) lives in `layout.tsx` files at various levels.  

- **Navigation**:  
  - Use Next.js `<Link>` component for internal navigation.  
  - Protect routes by wrapping pages in an auth-checking component so only signed-in users reach `/dashboard`.

## 7. Performance Optimization

1. **Pre-Rendering**: Next.js automatically server-side renders or statically generates pages at build time, reducing first-load time.  
2. **Code Splitting**: Each page only loads the JS it needs.  
3. **Lazy Loading**: Dynamically import heavy components (e.g., charts) with `next/dynamic`.  
4. **Image Optimization**: Use Next.js `<Image>` for automatic resizing and lazy loading.  
5. **Caching & CDN**: Deploy on Vercel (or similar) to serve assets from edge servers close to users.

## 8. Testing and Quality Assurance

- **Unit Tests**: Jest + React Testing Library to verify individual components render correctly and handle user interactions.  
- **Integration Tests**: Combine form flows or API calls using Jest or Playwright.  
- **End-to-End (E2E)**: Cypress (or Playwright) for full run-throughs—sign up, log in, view dashboard, submit scores.  
- **Linting & Formatting**: ESLint with TypeScript rules and Prettier ensures consistent code style.  
- **Continuous Integration**: Run tests and lint checks on each pull request using GitHub Actions.

## 9. Conclusion and Frontend Summary

This guideline shows how the `sols-rng-roblox-starter` frontend is structured for speed, reliability, and easy collaboration. Key takeaways:

- **Modern Stack**: Next.js, TypeScript, React, Tailwind CSS, shadcn/ui
- **Component-Based**: Reusable and well-organized for quick feature development
- **Strong Typing**: TypeScript + Drizzle ORM reduce bugs before they reach production
- **Performance**: Built-in Next.js optimizations and CDN deployment
- **Testing & Quality**: A clear strategy ensures ongoing reliability as the app grows

With these guidelines, any developer—novice or experienced—can understand, maintain, and extend the frontend to meet the needs of your Roblox game’s companion website.