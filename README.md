# Credence (Static)

This is a static HTML site intended for deployment on Vercel via GitHub.

## Files

- `index.html`: Entry point (redirects to `credence-v6 (1).html`)
- `credence-v6 (1).html`: Main app file
- `vercel.json`: Ensures all routes serve `index.html` (SPA-friendly)

## Important: add the logo file

Your HTML uses:

`<img src="my_photo.jpg" alt="Credence logo">`

Create this file in the repo root:

- `my_photo.jpg`

## Deploy to Vercel (via GitHub)

1. Create a GitHub repo and push this folder.
2. In Vercel: **New Project** → import the repo.
3. Framework preset: **Other** (no build).
4. Build command: **None**
5. Output directory: **./** (project root)
6. Deploy.

