#!/bin/bash

# Script to update Android app icons
# Place your master icon (1024x1024) as assets/images/app_icon.png
# This script will resize it for all Android densities

echo "Updating Android App Icons..."

# Check if ImageMagick is installed
if ! command -v convert &> /dev/null; then
    echo "ImageMagick not found. Please install it:"
    echo "Mac: brew install imagemagick"
    echo "Ubuntu: sudo apt-get install imagemagick"
    exit 1
fi

# Check if master icon exists
if [ ! -f "assets/images/app_icon.png" ]; then
    echo "Master icon not found at assets/images/app_icon.png"
    echo "Please create a 1024x1024px PNG icon first"
    exit 1
fi

# Create Android icons
echo "Generating Android icons..."

# MDPI (48x48)
convert assets/images/app_icon.png -resize 48x48 android/app/src/main/res/mipmap-mdpi/ic_launcher.png

# HDPI (72x72)
convert assets/images/app_icon.png -resize 72x72 android/app/src/main/res/mipmap-hdpi/ic_launcher.png

# XHDPI (96x96)
convert assets/images/app_icon.png -resize 96x96 android/app/src/main/res/mipmap-xhdpi/ic_launcher.png

# XXHDPI (144x144)
convert assets/images/app_icon.png -resize 144x144 android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png

# XXXHDPI (192x192)
convert assets/images/app_icon.png -resize 192x192 android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png

echo "Android icons updated successfully!"
echo "Clean and rebuild your app to see the changes:"
echo "flutter clean && flutter pub get && flutter run"