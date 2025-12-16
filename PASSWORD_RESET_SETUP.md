# Firebase Password Reset Email Setup

## Why Are You Not Receiving Reset Emails?

Firebase needs to be configured to send password reset emails. Follow these steps:

---

## STEP 1: Enable Email/Password Authentication in Firebase

1. Go to https://console.firebase.google.com
2. Select your **profe8act5** project
3. Go to **Authentication** (in the left sidebar)
4. Click **Sign-in method**
5. Look for **Email/Password**
6. Click it and make sure it's **ENABLED** (toggle should be blue)
7. Click **Save**

---

## STEP 2: Configure Email Templates

1. Still in **Authentication**, go to **Templates** (or **Email Templates**)
2. Look for **Password reset**
3. Click on it to customize (or leave default)
4. Make sure the template is **Published**
5. Check that:
   - Email subject: "Reset your password"
   - Email is coming from "Firebase" or your domain
   - The reset link is present in the email

---

## STEP 3: Important - Check Email Delivery Settings

Firebase should send emails automatically, but sometimes you need to set up a "custom domain":

1. In Firebase Console, go to **Authentication** → **Templates**
2. Look for any warning about "No custom sender domain"
3. If you see a warning, click **Set up custom domain**
4. Follow the steps to add a domain (or use Firebase's default domain)

---

## STEP 4: Test the Feature

1. Rebuild your app:
   ```powershell
   cd "C:\Users\aldri\Flutter_Projects\profe8act5"
   flutter clean
   flutter pub get
   flutter run -d RMX3241
   ```

2. On the login screen, click **Forgot Password?**
3. Enter your email address (must be an account that exists in Firebase)
4. Click **Send Reset Link**
5. **Check your email** (including spam/junk folder)

---

## STEP 5: If You Still Don't Receive Emails

### Check These Things:

1. **Email is registered in Firebase**
   - The email must match an account in your Firebase project
   - Go to Authentication → Users to see all registered accounts

2. **Spam/Junk Folder**
   - Sometimes Firebase emails go to spam
   - Add "noreply@firebase.com" to contacts to ensure delivery

3. **Check Email Configuration**
   - In Firebase Console → Project Settings → Email address
   - Make sure a valid email is set there

4. **Try a Different Email**
   - Create a test account with a different email
   - Try the password reset with that email

---

## Troubleshooting Error Messages

### "No account found with this email address"
- The email isn't registered in Firebase
- Go to Sign Up and create an account first
- Then try forgot password

### "Too many reset requests. Please try again later."
- You've sent too many reset requests
- Wait a few minutes and try again

### "The email address is not valid"
- Double-check your email spelling
- Make sure it has @ and a domain

---

## What Happens After User Clicks Reset Link

1. User receives email with reset link
2. User clicks the link (might open in browser)
3. Firebase shows a page to enter new password
4. User enters and confirms new password
5. Password is updated
6. User can login with new password

---

## Important Notes

📌 **Reset links are valid for 1 hour** - User must click within 1 hour

📌 **Security**: Firebase handles password reset securely through their own pages

📌 **Gmail Users**: Gmail sometimes hides emails unless from trusted senders
   - First time might go to spam
   - Once confirmed, future emails go to inbox

---

## If Emails Still Don't Work

This could mean:

1. **Firebase is blocking your domain** - Set up custom domain in templates
2. **Email service quota exceeded** - Firebase has limits, contact support
3. **Project not properly configured** - Delete this project and create a new one

If nothing works, try creating a brand new Firebase project and linking it to your app.

---

## Quick Checklist ✓

- [ ] Email/Password authentication is ENABLED
- [ ] Password reset template is PUBLISHED
- [ ] You have a valid account in Firebase (check Users list)
- [ ] You've checked spam/junk folder
- [ ] The email address you're using actually exists in Firebase Users
- [ ] App has been rebuilt with `flutter clean && flutter pub get`
