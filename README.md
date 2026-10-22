# Case Buddy

AI-powered consulting and finance case preparation. Two modes:

- *Learn:* browse a structured case repository (no AI needed).
- *Practice:* run a case with an AI interviewer, then get an evaluation.

   > Status: Steps 1 to 3 done (foundation, database, Learn section). Next: login.

## Tech stack

Next.js (App Router) · TypeScript · Tailwind CSS · later: Supabase, Gemini, Vercel

## Prerequisites

- Node.js LTS (20.9 or newer)
- Git

## Run it locally

bash
git clone https://github.com/2007deeshagupta-crypto/case-prep-buddy.git
cd case-prep-buddy
npm install
copy .env.example .env.local
npm run dev


Open http://localhost:3000. (If port 3000 is busy, Next.js prints the address it chose instead.)

## Useful commands

| Command | What it does |
| --- | --- |
| npm run dev | Start the app locally |
| npm run build | Make a production build |
| npm run lint | Check code style |

## Folder guide


src/app/          Pages and API routes
src/components/   Screens' building blocks (ui, learn, practice)
src/lib/          Non-screen logic (supabase, ai, engine, evaluation, cases)
src/types/        Shared TypeScript types
prompts/          AI prompt templates, kept separate from code and case data
supabase/         Database migrations and seed data
docs/             Notes and architecture


### Rules to keep as the project grows

- Screens (components/) never import AI code from lib/ai.
- Secrets live only in .env.local. Never commit it. Never put secrets in variables starting with NEXT_PUBLIC_.

## Teamwork rules

- Never work directly on main.
- One small change per branch. Branch names: feat/..., fix/..., chore/..., docs/...
- Every change goes through a pull request, and the other person reviews and merges it.
- Before starting new work:
bash
  git checkout main
  git pull
  git checkout -b feat/my-change


## Contributors

- Barkha
- Deesha Gupta