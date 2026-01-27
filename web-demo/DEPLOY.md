# Deploying HealthPulse to Vercel (Zero Cost)

This guide walks you through deploying HealthPulse with:
- **Vercel** (Hobby plan - free)
- **Turso** (Starter plan - free: 9GB storage, 500 databases)

## Prerequisites

- GitHub account
- Vercel account (sign up at vercel.com)
- Turso account (sign up at turso.tech)

## Step 1: Set Up Turso Database (Free)

1. **Install Turso CLI:**
   ```bash
   brew install tursodatabase/tap/turso
   ```

2. **Login to Turso:**
   ```bash
   turso auth login
   ```

3. **Create a database:**
   ```bash
   turso db create healthpulse
   ```

4. **Get your database URL:**
   ```bash
   turso db show healthpulse --url
   ```
   Copy the URL (looks like: `libsql://healthpulse-username.turso.io`)

5. **Create an auth token:**
   ```bash
   turso db tokens create healthpulse
   ```
   Copy the token.

## Step 2: Push Schema to Turso

Update your `.env.local` with the Turso credentials:
```bash
TURSO_DATABASE_URL=libsql://healthpulse-username.turso.io
TURSO_AUTH_TOKEN=your-token-here
```

Then push the schema:
```bash
npm run db:push
```

## Step 3: Deploy to Vercel

### Option A: Deploy via Vercel CLI

1. **Install Vercel CLI:**
   ```bash
   npm i -g vercel
   ```

2. **Login:**
   ```bash
   vercel login
   ```

3. **Deploy:**
   ```bash
   vercel
   ```

4. **Set environment variables:**
   ```bash
   vercel env add TURSO_DATABASE_URL
   vercel env add TURSO_AUTH_TOKEN
   ```

5. **Redeploy to production:**
   ```bash
   vercel --prod
   ```

### Option B: Deploy via Vercel Dashboard

1. Push your code to GitHub
2. Go to [vercel.com/new](https://vercel.com/new)
3. Import your repository
4. Add environment variables:
   - `TURSO_DATABASE_URL` = your Turso URL
   - `TURSO_AUTH_TOKEN` = your Turso token
5. Click Deploy

## Step 4: Seed the Production Database

After deployment, seed your database by visiting:
```
https://your-app.vercel.app/api/seed
```

Or run:
```bash
curl -X POST https://your-app.vercel.app/api/seed
```

## Cost Breakdown (Free Tier Limits)

| Service | Free Tier |
|---------|-----------|
| Vercel Hobby | 100GB bandwidth, 100 deployments/day |
| Turso Starter | 9GB storage, 500 databases, 25B row reads/mo |

**Total Monthly Cost: $0**

## Troubleshooting

### Database connection errors
- Verify your `TURSO_DATABASE_URL` starts with `libsql://`
- Ensure `TURSO_AUTH_TOKEN` is set correctly
- Check Vercel environment variables are set for Production

### Build errors
- Run `npm run build` locally to check for issues
- Ensure all dependencies are in `package.json`

## Local Development

```bash
# Install dependencies
npm install

# Push schema to local SQLite
npm run db:push

# Start dev server
npm run dev

# Seed database
curl -X POST http://localhost:3000/api/seed
```
