#!/bin/bash

# Script to set up iOS configuration for Flutter app
# This script automates the process of:
# 1. Creating Environment.xcconfig with app configuration
# 2. Updating Debug.xcconfig and Release.xcconfig to include Environment.xcconfig
# 3. Ensuring project.pbxproj uses the variables correctly

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Default values
APP_NAME=""
APP_VERSION=""
BUILD_NUMBER=""
BUNDLE_ID=""

# Function to prompt for input with default value
prompt_with_default() {
  local prompt="$1"
  local default="$2"
  local var_name="$3"
  local user_input

  if [ -z "${!var_name}" ]; then
    # Only prompt if the variable is not already set via command line
    echo -en "${prompt} [${YELLOW}${default}${NC}]: "
    read user_input
    if [ -z "$user_input" ]; then
      eval "$var_name=\"$default\""
    else
      eval "$var_name=\"$user_input\""
    fi
  fi
}

# Function to display script usage
show_usage() {
  echo -e "Usage: $0 [options]"
  echo -e "Options:"
  echo -e "  -n, --name NAME         Set app name (default: $APP_NAME)"
  echo -e "  -v, --version VERSION   Set app version (default: $APP_VERSION)"
  echo -e "  -b, --build BUILD       Set build number (default: $BUILD_NUMBER)"
  echo -e "  -i, --bundle-id ID      Set bundle identifier (default: $BUNDLE_ID)"
  echo -e "  -h, --help              Show this help message"
  exit 1
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -n|--name)
      APP_NAME="$2"
      shift 2
      ;;
    -v|--version)
      APP_VERSION="$2"
      shift 2
      ;;
    -b|--build)
      BUILD_NUMBER="$2"
      shift 2
      ;;
    -i|--bundle-id)
      BUNDLE_ID="$2"
      shift 2
      ;;
    -h|--help)
      show_usage
      ;;
    *)
      echo -e "${RED}Unknown option: $1${NC}"
      show_usage
      ;;
  esac
done

# Check if we're in the Flutter project root
if [ ! -d "ios" ]; then
  echo -e "${RED}Error: 'ios' directory not found. Please run this script from your Flutter project root.${NC}"
  exit 1
fi

# Prompt for values if not provided via command line
echo -e "${GREEN}Flutter iOS Configuration Setup${NC}"
echo -e "${YELLOW}Please provide the following information:${NC}"

# Default values for prompts
DEFAULT_APP_NAME="Ajar"
DEFAULT_APP_VERSION="1.0.0"
DEFAULT_BUILD_NUMBER="1"
DEFAULT_BUNDLE_ID="com.dcodax.ajar.app"

# Prompt for each value
prompt_with_default "App Name" "$DEFAULT_APP_NAME" "APP_NAME"
prompt_with_default "App Version" "$DEFAULT_APP_VERSION" "APP_VERSION"
prompt_with_default "Build Number" "$DEFAULT_BUILD_NUMBER" "BUILD_NUMBER"
prompt_with_default "Bundle ID" "$DEFAULT_BUNDLE_ID" "BUNDLE_ID"

echo -e "\n${GREEN}Using the following configuration:${NC}"
echo -e "  App Name: ${YELLOW}$APP_NAME${NC}"
echo -e "  App Version: ${YELLOW}$APP_VERSION${NC}"
echo -e "  Build Number: ${YELLOW}$BUILD_NUMBER${NC}"
echo -e "  Bundle ID: ${YELLOW}$BUNDLE_ID${NC}"
echo -e ""

# Create ios/Flutter directory if it doesn't exist
if [ ! -d "ios/Flutter" ]; then
  echo -e "${YELLOW}Creating ios/Flutter directory...${NC}"
  mkdir -p ios/Flutter
fi

# Create Environment.xcconfig
echo -e "${GREEN}Creating Environment.xcconfig...${NC}"
cat > ios/Flutter/Environment.xcconfig << EOF
APP_NAME = $APP_NAME
APP_VERSION = $APP_VERSION
BUILD_NUMBER = $BUILD_NUMBER
BUNDLE_ID = $BUNDLE_ID
EOF
echo -e "${GREEN}✓ Created Environment.xcconfig${NC}"

# Update Debug.xcconfig
echo -e "${GREEN}Updating Debug.xcconfig...${NC}"
if [ -f "ios/Flutter/Debug.xcconfig" ]; then
  # Always recreate the file to ensure it has the correct variable mappings
  cat > ios/Flutter/Debug.xcconfig << EOF
#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.debug.xcconfig"
#include "Generated.xcconfig"
#include "Environment.xcconfig"

MY_APP_NAME = \${APP_NAME}
MY_MARKETING_VERSION = \${APP_VERSION}
MY_CURRENT_PROJECT_VERSION = \${BUILD_NUMBER}
MY_BUNDLE_ID = \${BUNDLE_ID}
EOF
  echo -e "${GREEN}✓ Updated Debug.xcconfig${NC}"
else
  # Create Debug.xcconfig if it doesn't exist
  cat > ios/Flutter/Debug.xcconfig << EOF
#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.debug.xcconfig"
#include "Generated.xcconfig"
#include "Environment.xcconfig"

MY_APP_NAME = \${APP_NAME}
MY_MARKETING_VERSION = \${APP_VERSION}
MY_CURRENT_PROJECT_VERSION = \${BUILD_NUMBER}
MY_BUNDLE_ID = \${BUNDLE_ID}
EOF
  echo -e "${GREEN}✓ Created Debug.xcconfig${NC}"
fi

# Update Release.xcconfig
echo -e "${GREEN}Updating Release.xcconfig...${NC}"
if [ -f "ios/Flutter/Release.xcconfig" ]; then
  # Always recreate the file to ensure it has the correct variable mappings
  cat > ios/Flutter/Release.xcconfig << EOF
#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.release.xcconfig"
#include "Generated.xcconfig"
#include "Environment.xcconfig"

MY_APP_NAME = \${APP_NAME}
MY_MARKETING_VERSION = \${APP_VERSION}
MY_CURRENT_PROJECT_VERSION = \${BUILD_NUMBER}
MY_BUNDLE_ID = \${BUNDLE_ID}
EOF
  echo -e "${GREEN}✓ Updated Release.xcconfig${NC}"
else
  # Create Release.xcconfig if it doesn't exist
  cat > ios/Flutter/Release.xcconfig << EOF
#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.release.xcconfig"
#include "Generated.xcconfig"
#include "Environment.xcconfig"

MY_APP_NAME = \${APP_NAME}
MY_MARKETING_VERSION = \${APP_VERSION}
MY_CURRENT_PROJECT_VERSION = \${BUILD_NUMBER}
MY_BUNDLE_ID = \${BUNDLE_ID}
EOF
  echo -e "${GREEN}✓ Created Release.xcconfig${NC}"
fi

# Update project.pbxproj configuration
echo -e "${GREEN}Updating project.pbxproj...${NC}"
PROJECT_FILE="ios/Runner.xcodeproj/project.pbxproj"

if [ -f "$PROJECT_FILE" ]; then
  # Create a backup
  cp "$PROJECT_FILE" "$PROJECT_FILE.bak"

  # Function to update hardcoded values to use variables (only in Runner target sections)
  update_hardcoded_values() {
    local file="$1"

    # Use awk to process the file and only update Runner target sections
    awk '
    BEGIN {
      in_runner_section = 0
    }

    # Detect Runner target sections (those with baseConfigurationReference to Debug.xcconfig or Release.xcconfig)
    /baseConfigurationReference.*Debug\.xcconfig|baseConfigurationReference.*Release\.xcconfig/ {
      in_runner_section = 1
    }

    # Detect end of current section
    /^[[:space:]]*};$/ {
      in_runner_section = 0
    }

    # Update hardcoded values only in Runner sections
    {
      if (in_runner_section) {
        # Update hardcoded MARKETING_VERSION to use variable
        if ($0 ~ /MARKETING_VERSION = [0-9][0-9.]*;/ && $0 !~ /\${MY_MARKETING_VERSION}/) {
          gsub(/MARKETING_VERSION = [0-9][0-9.]*;/, "MARKETING_VERSION = \"${MY_MARKETING_VERSION}\";")
        }
        # Update hardcoded CURRENT_PROJECT_VERSION to use variable
        if ($0 ~ /CURRENT_PROJECT_VERSION = [0-9][0-9]*;/ && $0 !~ /\$(MY_CURRENT_PROJECT_VERSION)/) {
          gsub(/CURRENT_PROJECT_VERSION = [0-9][0-9]*;/, "CURRENT_PROJECT_VERSION = \"$(MY_CURRENT_PROJECT_VERSION)\";")
        }
        # Update hardcoded PRODUCT_BUNDLE_IDENTIFIER to use variable
        if ($0 ~ /PRODUCT_BUNDLE_IDENTIFIER = [a-zA-Z][a-zA-Z0-9._-]*;/ && $0 !~ /\${MY_BUNDLE_ID}/) {
          gsub(/PRODUCT_BUNDLE_IDENTIFIER = [a-zA-Z][a-zA-Z0-9._-]*;/, "PRODUCT_BUNDLE_IDENTIFIER = \"${MY_BUNDLE_ID}\";")
        }
      }
      print
    }
    ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
  }

  # First, update any existing hardcoded values to use variables
  update_hardcoded_values "$PROJECT_FILE"

  # Check if the required settings are already present in Runner target configurations
  has_display_name=$(grep -c 'INFOPLIST_KEY_CFBundleDisplayName = "${MY_APP_NAME}";' "$PROJECT_FILE" 2>/dev/null)
  has_marketing_version=$(grep -c 'MARKETING_VERSION = "${MY_MARKETING_VERSION}";' "$PROJECT_FILE" 2>/dev/null)
  has_bundle_id=$(grep -c 'PRODUCT_BUNDLE_IDENTIFIER = "${MY_BUNDLE_ID}";' "$PROJECT_FILE" 2>/dev/null)
  has_project_version=$(grep -c 'CURRENT_PROJECT_VERSION = "$(MY_CURRENT_PROJECT_VERSION)";' "$PROJECT_FILE" 2>/dev/null)

  # Set defaults if grep fails
  has_display_name=${has_display_name:-0}
  has_marketing_version=${has_marketing_version:-0}
  has_bundle_id=${has_bundle_id:-0}
  has_project_version=${has_project_version:-0}

  # We expect at least 2-3 occurrences of each setting (Debug, Release, and possibly Profile configurations)
  if [ "$has_display_name" -ge 2 ] && [ "$has_marketing_version" -ge 2 ] && [ "$has_bundle_id" -ge 2 ] && [ "$has_project_version" -ge 2 ]; then
    echo -e "${GREEN}✓ project.pbxproj already configured correctly${NC}"
  else
    echo -e "${YELLOW}⚠ project.pbxproj needs additional configuration${NC}"

    # Add missing settings after INFOPLIST_FILE lines in Runner target sections
    if [ "$has_display_name" -lt 2 ]; then
      sed -i '' '/INFOPLIST_FILE = Runner\/Info.plist;/a\
					INFOPLIST_KEY_CFBundleDisplayName = "${MY_APP_NAME}";
' "$PROJECT_FILE"
    fi

    if [ "$has_marketing_version" -lt 2 ]; then
      sed -i '' '/INFOPLIST_FILE = Runner\/Info.plist;/a\
					MARKETING_VERSION = "${MY_MARKETING_VERSION}";
' "$PROJECT_FILE"
    fi

    if [ "$has_bundle_id" -lt 2 ]; then
      sed -i '' '/INFOPLIST_FILE = Runner\/Info.plist;/a\
					PRODUCT_BUNDLE_IDENTIFIER = "${MY_BUNDLE_ID}";
' "$PROJECT_FILE"
    fi

    if [ "$has_project_version" -lt 2 ]; then
      sed -i '' '/INFOPLIST_FILE = Runner\/Info.plist;/a\
					CURRENT_PROJECT_VERSION = "$(MY_CURRENT_PROJECT_VERSION)";
' "$PROJECT_FILE"
    fi

    echo -e "${GREEN}✓ Updated project.pbxproj${NC}"
  fi
else
  echo -e "${RED}Error: project.pbxproj not found at $PROJECT_FILE${NC}"
  exit 1
fi

# Update Info.plist to use the variables
echo -e "${GREEN}Updating Info.plist...${NC}"
INFO_PLIST="ios/Runner/Info.plist"

if [ -f "$INFO_PLIST" ]; then
  # Create a backup
  cp "$INFO_PLIST" "$INFO_PLIST.bak"

  # Function to update or add a plist entry
  update_plist_entry() {
    local key="$1"
    local value="$2"
    local file="$3"

    if grep -q "<key>${key}</key>" "$file"; then
      # Update existing entry - use a more reliable approach
      # First, find the line number of the key
      local key_line=$(grep -n "<key>${key}</key>" "$file" | cut -d: -f1)
      if [ -n "$key_line" ]; then
        # Replace the next line (which should be the string value)
        local value_line=$((key_line + 1))
        sed -i '' "${value_line}s|<string>.*</string>|<string>${value}</string>|" "$file"
      fi
    else
      # Add the entry if it doesn't exist - add before CFBundleName if it exists
      if grep -q "<key>CFBundleName</key>" "$file"; then
        sed -i '' "/<key>CFBundleName<\/key>/i\\
		<key>${key}</key>\\
		<string>${value}</string>" "$file"
      fi
    fi
  }

  # Update plist entries
  update_plist_entry "CFBundleDisplayName" "\${MY_APP_NAME}" "$INFO_PLIST"
  update_plist_entry "CFBundleName" "\${MY_APP_NAME}" "$INFO_PLIST"
  update_plist_entry "CFBundleShortVersionString" "\$(MARKETING_VERSION)" "$INFO_PLIST"
  update_plist_entry "CFBundleVersion" "\$(CURRENT_PROJECT_VERSION)" "$INFO_PLIST"
  update_plist_entry "CFBundleIdentifier" "\$(PRODUCT_BUNDLE_IDENTIFIER)" "$INFO_PLIST"

  echo -e "${GREEN}✓ Updated Info.plist${NC}"
else
  echo -e "${RED}Error: Info.plist not found at $INFO_PLIST${NC}"
  exit 1
fi

echo -e "${GREEN}Configuration setup complete!${NC}"
echo -e "${YELLOW}You can now build your app with the following configuration:${NC}"
echo -e "  App Name: ${GREEN}$APP_NAME${NC}"
echo -e "  App Version: ${GREEN}$APP_VERSION${NC}"
echo -e "  Build Number: ${GREEN}$BUILD_NUMBER${NC}"
echo -e "  Bundle ID: ${GREEN}$BUNDLE_ID${NC}"
echo -e "\nTo change these values in the future, either:"
echo -e "1. Edit ios/Flutter/Environment.xcconfig directly"
echo -e "2. Run this script again with different parameters"
