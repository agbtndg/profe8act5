# Railway Deployment Guide - Complete Setup

## Overview
This guide helps you deploy your E-Commerce Flutter app's backend to Railway, so it works anywhere (school, home, etc.) instead of being limited to your home network.

## Why Railway?
- ✅ Free tier with 5GB storage
- ✅ Works worldwide
- ✅ MySQL database included
- ✅ Simple GitHub integration
- ✅ No configuration needed (mostly automatic)

---

## Quick Setup (5-10 minutes)

### **STEP 1: Prepare GitHub**

```bash
# Navigate to your project folder
cd C:\Users\aldri\Flutter_Projects\profe8act5

# Initialize git (if not already done)
git init

# Add all files
git add .

# Commit
git commit -m "E-commerce app - ready for Railway"

# Rename branch to main
git branch -M main
```

### **STEP 2: Create GitHub Repository**

1. Go to https://github.com/new
2. Create new repository named: **`ecommerce-api`**
3. Choose "Public" (so Railway can access it)
4. **Do NOT** initialize with README (you already have files)
5. Click "Create repository"

6. Copy the commands shown (will look like):
```bash
git remote add origin https://github.com/YOUR_USERNAME/ecommerce-api.git
git push -u origin main
```

7. Run those commands in your terminal:
```bash
git remote add origin https://github.com/YOUR_USERNAME/ecommerce-api.git
git push -u origin main
```

### **STEP 3: Deploy on Railway**

1. Go to https://railway.app
2. Click **"Login with GitHub"** (sign up if needed)
3. Authorize Railway to access your GitHub repos
4. Click **"+ New Project"**
5. Click **"Deploy from GitHub"**
6. Select your **`ecommerce-api`** repository
7. Railway will auto-detect PHP and set it up
8. Wait for initial build (~5 mins)

### **STEP 4: Add MySQL Database**

1. In your Railway project, click **"+ Add Service"**
2. Select **"MySQL"**
3. Wait for MySQL to initialize
4. Click on the MySQL service
5. Note the credentials in "Variables":
   - `MYSQL_HOST`
   - `MYSQL_USER`  
   - `MYSQL_PASSWORD`
   - `MYSQL_DATABASE`

### **STEP 5: Set Environment Variables**

1. In your Railway project, click on the **PHP service**
2. Go to **"Variables"** tab
3. Add these variables (from your MySQL service):
   ```
   DB_HOST = (copy from MySQL MYSQL_HOST)
   DB_USER = (copy from MySQL MYSQL_USER)
   DB_PASSWORD = (copy from MySQL MYSQL_PASSWORD)
   DB_NAME = ecommerce_db
   DB_PORT = 3306
   ```
4. Save

5. Go back and click **"Redeploy"** to apply changes

### **STEP 6: Get Your Public API URL**

1. In Railway, click on the **PHP service**
2. Look for **"Domains"** section
3. You'll see a URL like: `https://your-api-xxxxx.railway.app`
4. **Copy this URL** - you'll need it!

### **STEP 7: Update Your Flutter App**

Open: `lib/services/api_service.dart`

Find this line (around line 6):
```dart
static const String _baseUrl = 'http://192.168.1.4/ecommerce-api';
```

Replace it with your Railway URL:
```dart
static const String _baseUrl = 'https://your-api-xxxxx.railway.app';
```

Also check for any other hardcoded `192.168.1.4` addresses and replace them.

### **STEP 8: Test It!**

```bash
flutter run -d chrome
```

Your app should now work! Test:
- Login
- Browse products
- Add to cart
- Checkout
- Everything should work without needing your home server!

---

## Troubleshooting

### **"Network is unreachable" error**
- ❌ Old API URL still hardcoded
- ✅ Double-check you updated all `192.168.1.4` references
- ✅ Use Ctrl+F to find all occurrences

### **API returns empty results**
- ❌ MySQL not initialized
- ✅ Go to Railway MySQL service and check it's running
- ✅ Verify database name is `ecommerce_db`

### **Images don't load**
- ❌ Firebase Storage URLs are fine (cloud-based)
- ✅ Check that Firebase credentials are still valid
- ✅ Images should load - they're stored in Firebase, not your server

### **Database connection fails**
- ❌ Wrong environment variables
- ✅ Go to MySQL service → Variables
- ✅ Verify `MYSQL_HOST`, `MYSQL_USER`, `MYSQL_PASSWORD` are correct
- ✅ Create the `ecommerce_db` database first

---

## Creating ecommerce_db Database

If MySQL is empty, you need to create your database and tables.

**Option 1: Use MySQL Workbench** (if you have it)
- Connect to Railway MySQL
- Run your database schema SQL script

**Option 2: Use Railway Terminal**
1. In Railway, click MySQL service
2. Click "Terminal"
3. Run:
```sql
CREATE DATABASE ecommerce_db;
USE ecommerce_db;

-- Then paste your full schema here
-- (from your SQL script or database dump)
```

---

## What Happens Next

✅ **At school:**
- App connects to Railway API ✨
- Works perfectly
- No network errors

✅ **At home:**
- Can either:
  - Use Railway API (works everywhere)
  - OR use local `192.168.1.4` by reverting the URL
  - (Best to stick with Railway for consistency)

✅ **For your professor:**
- App works without needing server setup
- Looks professional
- Can be accessed online

---

## Important Notes

⏱️ **Railway Auto-Pause:**
- Inactive projects pause after 7 days
- Just access the app to wake it up
- No data loss, just starts fresh

💰 **Free Tier:**
- 5GB storage per month (plenty)
- Enough for learning project
- Upgrade if you need more later

🔒 **Security:**
- Keep your GitHub repo private if sensitive
- Don't commit `.env` files (we use system variables instead)
- Railway provides SSL/HTTPS automatically

---

## Support

If you get stuck:
1. Check Railway deployment logs (click service → "Logs")
2. Try hot reload in Flutter (`r` in terminal)
3. Check that all 3 components work:
   - ✅ GitHub repo has code
   - ✅ Railway MySQL is running
   - ✅ Railway PHP service is running
   - ✅ Flutter app points to correct URL

Good luck! 🚀
