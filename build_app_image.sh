#!/bin/bash
set -e

APPDIR="ReCon.AppDir"
OUTPUT="ReCon-x86_64.AppImage"

echo ":: Cleaning previous build..."
rm -rf "$APPDIR" "$OUTPUT"

echo ":: Building Flutter release..."
flutter build linux --release

echo ":: Setting up AppDir..."
mkdir -p "$APPDIR/usr/bin"
mkdir -p "$APPDIR/usr/share/icons/hicolor/512x512/apps"

echo ":: Copying bundle..."
cp -r build/linux/x64/release/bundle/. "$APPDIR/usr/bin/"

echo ":: Copying icon..."
cp assets/images/logo512.png "$APPDIR/usr/share/icons/hicolor/512x512/apps/recon.png"
cp assets/images/logo512.png "$APPDIR/recon.png"

echo ":: Creating .desktop file..."
cat > "$APPDIR/recon.desktop" << EOF
[Desktop Entry]
Name=ReCon
Exec=recon
Icon=recon
Terminal=false
Type=Application
Categories=Network;InstantMessaging;
EOF

echo ":: Creating AppRun..."
cat > "$APPDIR/AppRun" << 'EOF'
#!/bin/sh
cd "$(dirname "$0")/usr/bin"
exec ./recon "$@"
EOF
chmod +x "$APPDIR/AppRun"

echo ":: Building AppImage..."
appimagetool "$APPDIR" "$OUTPUT"

echo ":: Done! Output: $OUTPUT"
