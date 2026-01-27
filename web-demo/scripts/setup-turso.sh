#!/bin/bash

# HealthPulse Turso Database Setup Script
# This script creates a Turso database and configures environment variables

set -e

echo "🚀 HealthPulse - Turso Database Setup"
echo "======================================"
echo ""

# Check if turso CLI is installed
if ! command -v turso &> /dev/null; then
    echo "❌ Turso CLI not found. Installing..."
    brew install tursodatabase/tap/turso
fi

# Check if user is logged in
if ! turso auth whoami &> /dev/null; then
    echo "🔐 Please login to Turso..."
    turso auth login
fi

echo ""
echo "✅ Logged in as: $(turso auth whoami)"
echo ""

# Create database
DB_NAME="healthpulse"
echo "📦 Creating database: $DB_NAME"

if turso db show $DB_NAME &> /dev/null; then
    echo "⚠️  Database '$DB_NAME' already exists. Using existing database."
else
    turso db create $DB_NAME
    echo "✅ Database created successfully!"
fi

echo ""
echo "🔗 Getting database credentials..."

# Get database URL
DB_URL=$(turso db show $DB_NAME --url)
echo "Database URL: $DB_URL"

# Create auth token
echo ""
echo "🔑 Creating auth token..."
DB_TOKEN=$(turso db tokens create $DB_NAME)

# Update .env.local
echo ""
echo "💾 Updating .env.local file..."
cat > .env.local << EOF
# Turso Database Configuration
TURSO_DATABASE_URL=$DB_URL
TURSO_AUTH_TOKEN=$DB_TOKEN
EOF

echo "✅ .env.local updated!"

# Push schema to database
echo ""
echo "📋 Pushing database schema..."
npm run db:push

echo ""
echo "✅ Setup complete!"
echo ""
echo "📝 Next steps:"
echo "   1. Run 'npm run dev' to start the development server"
echo "   2. Visit http://localhost:3000/api/seed to seed the database"
echo "   3. For Vercel deployment, add these environment variables:"
echo ""
echo "      TURSO_DATABASE_URL=$DB_URL"
echo "      TURSO_AUTH_TOKEN=$DB_TOKEN"
echo ""
echo "🎉 Happy tracking!"
