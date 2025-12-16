# Offline Mode Setup Guide

## What is Offline Mode?

Offline Mode allows your app to work **without any internet connection** using mock/test data. Perfect for:
- ✅ Demoing at school (no network needed)
- ✅ Testing all features
- ✅ Showing functionality without backend dependency

## How to Enable Offline Mode

### Method 1: Toggle in App (Easy!) 🟢

1. **Open the app** on your device
2. **Look at the top-right corner** of the Product page
3. **Click the "Online" button** (green badge)
4. Button will turn **"Offline"** (red badge) 
5. **Banner appears** saying "Demo Mode: Using sample data"
6. All features now use **mock data** - no server needed!

### Method 2: Programmatic (for Developers)

In any Dart file, call:
```dart
import 'package:profe8act5/services/api_service.dart';

// Enable offline mode
ApiService.setOfflineMode(true);

// Disable offline mode
ApiService.setOfflineMode(false);
```

## What Works in Offline Mode?

✅ **All Features Use Mock Data:**
- ✅ Login/Register (any credentials work)
- ✅ Browse products (sample products loaded)
- ✅ View categories (Hotdog, Chorizo, Ham)
- ✅ Add to cart
- ✅ Checkout & place orders
- ✅ View your orders
- ✅ Buyer confirm delivery
- ✅ Seller view orders
- ✅ Seller update order status
- ✅ Admin analytics
- ✅ Profile viewing

## Mock Data Included

**Sample Products:**
1. **Delicious Hotdog** - ₱49.99 (25 in stock)
2. **Spicy Chorizo** - ₱59.99 (15 in stock)
3. **Quality Ham** - ₱129.99 (8 in stock)
4. **Classic Hotdog Combo** - ₱79.99 (30 in stock)

**Sample Buyers/Sellers:**
- Seller: Juan Seller (seller@test.com)
- Buyer: Maria Buyer (buyer@test.com)

**Sample Orders:**
- Past orders with various statuses (delivered, shipped, pending)
- Complete order details with items

## How It Works Behind the Scenes

When offline mode is enabled:

1. **Network Call Made** → App tries to reach server
2. **Connection Fails** → Automatically falls back to mock data
3. **Mock Data Returned** → App shows test data instead
4. **User Doesn't Notice** → UI looks the same!

All without any manual configuration needed!

## Use Cases

### Demo to Professor
```
1. Enable Offline Mode (red "Offline" button)
2. Show all features working
3. Professor sees fully functional e-commerce app
4. No need for server/network setup
```

### At School (No WiFi)
```
1. Toggle Offline Mode ON
2. App works completely
3. Toggle back ON when home (if needed)
```

### Testing New Features
```
1. Work on new feature locally
2. Enable Offline Mode
3. Test with mock data
4. Enable online mode to test with real server
```

## What If I Want Real Server?

**To use real server:**
1. Make sure you're on correct network (home WiFi with XAMPP)
2. Click "Offline" button to toggle to "Online" (green)
3. App will use real API at `192.168.1.4`
4. If server unreachable, auto-falls back to mock data

## Troubleshooting

**Q: Offline mode not showing "Demo Mode" banner?**
A: Scroll down to see it - it appears below the search bar on Products page

**Q: Data doesn't change in offline mode?**
A: That's normal! Mock data is fixed test data. To test data changes, use real server.

**Q: Can I edit offline mode data?**
A: Currently no - mock data is read-only. For now, use as demo/test only.

**Q: Will offline mode work on other devices?**
A: Yes! Any device running the app can toggle offline mode (no internet needed).

## Summary

✨ **Offline Mode = Demo Mode**
- Perfect for showing professor
- Works without internet
- Shows all app features
- No setup needed
- Just click a button!

🎉 **Now you can demo your app anywhere, anytime!**
