# HealthPulse Web Demo

A modern, full-stack health tracking web application built with Next.js 15, React 19, and Turso database.

![Next.js](https://img.shields.io/badge/Next.js-15.5-black?logo=next.js)
![React](https://img.shields.io/badge/React-19-blue?logo=react)
![TypeScript](https://img.shields.io/badge/TypeScript-5.7-blue?logo=typescript)
![Turso](https://img.shields.io/badge/Turso-SQLite-teal)
![Vercel](https://img.shields.io/badge/Deployed-Vercel-black?logo=vercel)

## ✨ Features

### 🎨 Modern UI/UX
- **Dark Mode Support** - Seamless light/dark theme switching with `next-themes`
- **Responsive Design** - Mobile-first design with Tailwind CSS
- **Smooth Animations** - Enhanced user experience with custom animations
- **Loading States** - Beautiful loading indicators and transitions

### 📊 Core Features
- **Dashboard** - Overview of health metrics with trend visualization
- **Log Entry** - Multi-step form for logging wellbeing, symptoms, and treatments
- **Insights** - Analytics with charts showing patterns and trends

### 🗄️ Database & API
- **Turso Database** - Edge-hosted SQLite with global replication
- **Drizzle ORM** - Type-safe database queries
- **Serverless API Routes** - Next.js API routes deployed as serverless functions
- **Real-time Data** - Instant updates across all views

## 🚀 Tech Stack

### Frontend
- **Next.js 15.5** - React framework with App Router
- **React 19** - Latest React with improved performance
- **TypeScript 5.7** - Type safety throughout
- **Tailwind CSS 3.4** - Utility-first styling
- **Recharts 2.15** - Data visualization
- **Lucide React 0.563** - Beautiful icons
- **next-themes 0.4** - Dark mode support

### Backend
- **Turso** - Distributed SQLite database
- **Drizzle ORM 0.45** - Type-safe ORM
- **@libsql/client 0.17** - Turso client library
- **Zod 3.25** - Schema validation

### Deployment
- **Vercel** - Serverless deployment platform
- **Edge Functions** - API routes deployed globally

## 📦 Installation

### Prerequisites
- Node.js 18+ 
- npm or yarn
- Turso CLI (for database setup)

### Setup

1. **Clone the repository**
```bash
git clone https://github.com/AmirhosseinOlyaei/HealthPulse.git
cd HealthPulse/web-demo
```

2. **Install dependencies**
```bash
npm install
```

3. **Set up Turso database**
```bash
# Run the automated setup script
./scripts/setup-turso.sh

# Or manually:
turso auth login
turso db create healthpulse
turso db show healthpulse --url
turso db tokens create healthpulse
```

4. **Configure environment variables**
```bash
# Create .env.local
TURSO_DATABASE_URL=libsql://your-database.turso.io
TURSO_AUTH_TOKEN=your-auth-token
```

5. **Push database schema**
```bash
npm run db:push
```

6. **Start development server**
```bash
npm run dev
```

7. **Seed the database**
Visit `http://localhost:3000/api/seed` or run:
```bash
curl -X POST http://localhost:3000/api/seed
```

## 🛠️ Development

### Available Scripts

```bash
npm run dev          # Start development server
npm run build        # Build for production
npm run start        # Start production server
npm run lint         # Run ESLint

npm run db:push      # Push schema to database
npm run db:generate  # Generate migrations
npm run db:studio    # Open Drizzle Studio
```

### Project Structure

```
web-demo/
├── app/                    # Next.js App Router
│   ├── api/               # API routes (serverless functions)
│   │   ├── entries/       # Health entries CRUD
│   │   ├── symptoms/      # Symptoms list
│   │   ├── treatments/    # Treatments list
│   │   └── seed/          # Database seeding
│   ├── layout.tsx         # Root layout with theme provider
│   ├── page.tsx           # Main application page
│   └── globals.css        # Global styles with dark mode
├── components/            # React components
│   ├── Dashboard.tsx      # Dashboard view
│   ├── LogEntry.tsx       # Entry logging form
│   ├── Insights.tsx       # Analytics view
│   ├── ThemeProvider.tsx  # Theme context provider
│   └── ThemeToggle.tsx    # Dark mode toggle
├── lib/                   # Utilities and database
│   ├── db/
│   │   ├── schema.ts      # Drizzle schema definitions
│   │   ├── index.ts       # Database client
│   │   └── seed.ts        # Seed data
│   └── types.ts           # TypeScript types
└── scripts/
    └── setup-turso.sh     # Automated database setup
```

## 🌐 Deployment

### Deploy to Vercel

1. **Push to GitHub**
```bash
git push origin main
```

2. **Deploy via Vercel CLI**
```bash
vercel --prod
```

3. **Set environment variables**
```bash
vercel env add TURSO_DATABASE_URL production
vercel env add TURSO_AUTH_TOKEN production
```

4. **Seed production database**
Visit your deployed URL at `/api/seed`

### Environment Variables

Required for production:
- `TURSO_DATABASE_URL` - Your Turso database URL
- `TURSO_AUTH_TOKEN` - Authentication token for Turso

## 📊 Database Schema

### Tables
- `healthEntries` - Daily health check-ins
- `symptoms` - Symptom catalog
- `treatments` - Treatment catalog
- `symptomEntries` - Logged symptoms with severity
- `treatmentEntries` - Logged treatments with effectiveness
- `hroQuestions` - Home-Reported Outcomes questions
- `hroResponses` - HRO questionnaire responses

### Relations
- One-to-many: `healthEntries` → `symptomEntries`
- One-to-many: `healthEntries` → `treatmentEntries`
- One-to-many: `healthEntries` → `hroResponses`
- Many-to-one: `symptomEntries` → `symptoms`
- Many-to-one: `treatmentEntries` → `treatments`

## 🎨 Theming

The app supports light and dark modes with a custom color system:

```css
/* Light mode */
--background: 0 0% 100%
--foreground: 222.2 84% 4.9%
--primary: 174 72% 56%

/* Dark mode */
--background: 222.2 84% 4.9%
--foreground: 210 40% 98%
--primary: 174 72% 56%
```

Toggle between themes using the button in the header.

## 🔒 Security

- Environment variables for sensitive data
- Server-side API routes for database access
- Type-safe queries with Drizzle ORM
- Input validation with Zod

## 📈 Performance

- **Edge Deployment** - Global CDN distribution
- **Serverless Functions** - Auto-scaling API routes
- **Static Generation** - Pre-rendered pages where possible
- **Code Splitting** - Optimized bundle sizes

## 🐛 Troubleshooting

### Database Connection Issues
```bash
# Verify environment variables
echo $TURSO_DATABASE_URL
echo $TURSO_AUTH_TOKEN

# Test connection
npm run db:push
```

### Build Errors
```bash
# Clear cache and rebuild
rm -rf .next node_modules
npm install
npm run build
```

### Vercel Deployment Issues
- Ensure environment variables are set in Vercel dashboard
- Check build logs for specific errors
- Verify Turso database is accessible

## 📝 API Endpoints

### GET `/api/entries`
Fetch all health entries with relations

### POST `/api/entries`
Create a new health entry
```json
{
  "date": "2026-01-27",
  "overallWellbeing": 8,
  "symptoms": [...],
  "treatments": [...],
  "notes": "Feeling great today"
}
```

### GET `/api/symptoms`
Get all available symptoms

### GET `/api/treatments`
Get all available treatments

### POST `/api/seed`
Seed database with sample data (development only)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

MIT License - see LICENSE file for details

## 🙏 Acknowledgments

- Inspired by [Folia Health](https://www.foliahealth.com)'s HRO methodology
- Built with modern web technologies
- Deployed on Vercel's edge network

---

**Live Demo**: [View on Vercel](https://web-demo-nbu1c2u4q-devarts.vercel.app)  
**Repository**: [GitHub](https://github.com/AmirhosseinOlyaei/HealthPulse)
