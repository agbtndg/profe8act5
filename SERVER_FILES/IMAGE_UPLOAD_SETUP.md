# Image Upload Setup Instructions

## Step 1: Upload PHP File to Server

1. Copy the `upload_image.php` file from `SERVER_FILES/` folder
2. Upload it to your server at: `/var/www/ecommerce-api/upload_image.php`
   (Same directory as your other API files like `products.php`)

## Step 2: Create Uploads Directory

On your server (192.168.1.4), run these commands:

```bash
# Navigate to your API directory
cd /var/www/ecommerce-api

# Create the uploads directory structure
mkdir -p uploads/products

# Set proper permissions so PHP can write to it
chmod 755 uploads
chmod 755 uploads/products

# Make sure the web server user owns it (usually www-data or apache)
sudo chown -R www-data:www-data uploads
# OR if using Apache:
# sudo chown -R apache:apache uploads
```

## Step 3: Test the Upload Endpoint

Test if it works by visiting in your browser:
```
http://192.168.1.4/ecommerce-api/upload_image.php
```

You should see an error message (that's normal - POST requests are required).

## Step 4: Rebuild Flutter App

```bash
flutter run -d RMX3241
```

## Step 5: Test Image Upload

1. Login as seller
2. Go to Products tab
3. Click "Add Product" (+ button)
4. Fill in product details
5. Tap the image area and select an image
6. Submit the form
7. The image will be uploaded to your server!

## How It Works

- When you select an image in the app, it's uploaded to your server
- Server saves it in `/uploads/products/` with a unique filename
- Server returns the full URL: `http://192.168.1.4/ecommerce-api/uploads/products/product_xxxxx.jpg`
- This URL is saved in the database
- The app loads the image from this URL

## Troubleshooting

**If upload fails with "Permission denied":**
```bash
sudo chmod 777 /var/www/ecommerce-api/uploads/products
```

**If you get 404 error:**
- Make sure `upload_image.php` is in the correct location
- Check your API base URL in the app matches your server

**If images don't display:**
- Check the URL in the database to make sure it's correct
- Try accessing the URL directly in a browser
- Make sure your server allows access to the `/uploads/` directory
