#!/bin/bash

# Configuration
SOURCE_REPO="../KryosPro"
APP_NAME="KryosPro"
DMG_NAME="KryosPro.dmg"
DIST_DIR="./dist"

# Colors for output
BLUE='\033[0;34m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}📦 Starting Release Package Process...${NC}"

# 1. Check if source repo exists
if [ ! -d "$SOURCE_REPO" ]; then
    echo -e "${RED}❌ Error: Source repository not found at $SOURCE_REPO${NC}"
    exit 1
fi

# 2. Build the app in the source repo
echo -e "${BLUE}🏗️  Building source code...${NC}"
cd "$SOURCE_REPO" || exit
./scripts/build.sh
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Error: Build failed in source repo.${NC}"
    exit 1
fi
cd - > /dev/null

# 3. Create dist directory
mkdir -p "$DIST_DIR"
rm -f "$DIST_DIR/$DMG_NAME"

# 4. Create DMG using hdiutil
echo -e "${BLUE}📀 Creating DMG...${NC}"
APP_BUNDLE="$SOURCE_REPO/$APP_NAME.app"

if [ ! -d "$APP_BUNDLE" ]; then
    echo -e "${RED}❌ Error: App bundle not found at $APP_BUNDLE${NC}"
    exit 1
fi

# Create a temporary directory for the DMG content
TMP_DMG_DIR=$(mktemp -d)
cp -R "$APP_BUNDLE" "$TMP_DMG_DIR/"
ln -s /Applications "$TMP_DMG_DIR/Applications"

# Create the DMG
hdiutil create -volname "$APP_NAME" -srcfolder "$TMP_DMG_DIR" -ov -format UDZO "$DIST_DIR/$DMG_NAME"

# Clean up
rm -rf "$TMP_DMG_DIR"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Successfully created DMG at $DIST_DIR/$DMG_NAME${NC}"
else
    echo -e "${RED}❌ Error: DMG creation failed.${NC}"
    exit 1
fi
