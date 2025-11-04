#!/bin/bash
# update-npm-versions.sh
#
# Safely finds and updates version-pinned npm packages in a Dockerfile.
#
# This script specifically looks for patterns like:
#   package@1.2.3
#   @scope/package@1.2.3
# It extracts the package name, finds its "latest" version, and replaces
# the old string with the new one.

set -e

DOCKERFILE="${1:-Dockerfile}"

if [ ! -f "$DOCKERFILE" ]; then
    echo "❌ Dockerfile not found: $DOCKERFILE"
    exit 1
fi

echo "🔍 Scanning $DOCKERFILE for version-pinned npm packages..."

# Regex to find package names followed by an @-version.
# Matches: @scope/package@1.2.3 or package@1.2.3
# It will find all unique occurrences in the Dockerfile.
grep -oE "(@[a-zA-Z0-9_-]+/[a-zA-Z0-9._-]+|[a-zA-Z0-9._-]+)@[0-9.]+" "$DOCKERFILE" | \
sort -u | \
while read -r OLD_PACKAGE_STRING; do
    echo ""
    echo "📦 Processing $OLD_PACKAGE_STRING..."

    # Extract just the package name (everything before the last @)
    # This uses sed to remove the version part (the last @ followed by digits/dots)
    PACKAGE_NAME=$(echo "$OLD_PACKAGE_STRING" | sed -E 's/@[0-9.]+$//')

    if [ -z "$PACKAGE_NAME" ]; then
        echo "⚠️  Could not parse package name from $OLD_PACKAGE_STRING"
        continue
    fi

    # Get latest version
    echo "   Fetching latest version for '$PACKAGE_NAME'..."
    LATEST_VERSION=$(npm view "$PACKAGE_NAME" version 2>/dev/null)

    if [ -z "$LATEST_VERSION" ]; then
        echo "⚠️  Could not fetch version for $PACKAGE_NAME. Skipping."
        continue
    fi

    echo "   Latest version is: $LATEST_VERSION"

    # Construct the new full package string
    NEW_PACKAGE_STRING="${PACKAGE_NAME}@${LATEST_VERSION}"

    # Check if an update is needed
    if [ "$OLD_PACKAGE_STRING" == "$NEW_PACKAGE_STRING" ]; then
        echo "   Already up-to-date. Skipping."
        continue
    fi

    # Update in Dockerfile
    # We search for the *exact* old string (OLD_PACKAGE_STRING)
    # and replace it with the *exact* new string (NEW_PACKAGE_STRING).
    # This is much safer and avoids the double-version bug.
    # We use | as the sed delimiter since the strings contain /
    sed -i.bak "s|${OLD_PACKAGE_STRING}|${NEW_PACKAGE_STRING}|g" "$DOCKERFILE"

    echo "   ✅ Updated $OLD_PACKAGE_STRING to $NEW_PACKAGE_STRING"
done

# Clean up backups
rm -f "$DOCKERFILE.bak"

echo ""
echo "🎉 All packages updated!"
echo "🚀 Run: docker build -f $DOCKERFILE -t your-image ."
echo "📦 Then run: docker run -it --rm -v \"\$PWD:/home/node/workspace\" --name \"\$(basename \"\$PWD\")-your-image\" your-image"
