#!/bin/bash
# Automated screenshot capture for App Store Connect
# Takes screenshots in 10 languages x 4 screens x 2 iPhone sizes

set -e

PROJECT_DIR="/Volumes/AI/claude/noodle-timer"
SCREENSHOTS_DIR="$PROJECT_DIR/screenshots"

# Simulators
IPHONE_MAX_ID="05CF3C21-5A1C-4A71-A7BF-18C3AB21F7C1"  # iPhone 17 Pro Max (6.7")
IPHONE_PRO_ID="649A955B-AE5C-4940-AFF1-04DA6B5ACDDD"  # iPhone 17 Pro (6.1")

# Languages: code -> locale identifier for simulator
declare -A LANG_LOCALES
LANG_LOCALES=(
  ["ja"]="ja"
  ["en"]="en"
  ["ko"]="ko"
  ["zh_Hans"]="zh-Hans"
  ["zh_Hant"]="zh-Hant"
  ["id"]="id"
  ["vi"]="vi"
  ["th"]="th"
  ["pt"]="pt-BR"
  ["es"]="es-MX"
)

declare -A LANG_REGIONS
LANG_REGIONS=(
  ["ja"]="JP"
  ["en"]="US"
  ["ko"]="KR"
  ["zh_Hans"]="CN"
  ["zh_Hant"]="TW"
  ["id"]="ID"
  ["vi"]="VN"
  ["th"]="TH"
  ["pt"]="BR"
  ["es"]="MX"
)

SCREENS=("timer" "analytics" "encyclopedia" "settings")
TAB_INDICES=(0 1 2 3)

take_screenshot() {
  local sim_id=$1
  local lang=$2
  local screen_name=$3
  local size_name=$4

  local out_dir="$SCREENSHOTS_DIR/$size_name/$lang"
  mkdir -p "$out_dir"

  xcrun simctl io "$sim_id" screenshot "$out_dir/${screen_name}.png" 2>/dev/null
  echo "  Captured: $out_dir/${screen_name}.png"
}

run_for_simulator() {
  local sim_id=$1
  local size_name=$2

  echo "=== $size_name ==="

  for lang_code in ja en ko zh_Hans zh_Hant id vi th pt es; do
    local locale="${LANG_LOCALES[$lang_code]}"
    local region="${LANG_REGIONS[$lang_code]}"

    echo "--- $lang_code ($locale / $region) ---"

    # Shutdown simulator
    xcrun simctl shutdown "$sim_id" 2>/dev/null || true
    sleep 1

    # Set locale
    local sim_plist="$HOME/Library/Developer/CoreSimulator/Devices/$sim_id/data/Library/Preferences/.GlobalPreferences.plist"

    # Change language and region
    plutil -replace AppleLanguages -json "[\"$locale\"]" "$sim_plist" 2>/dev/null || true
    plutil -replace AppleLocale -json "\"${locale}_${region}\"" "$sim_plist" 2>/dev/null || true

    # Boot simulator
    xcrun simctl boot "$sim_id" 2>/dev/null || true

    # Wait for boot
    sleep 5

    # Build and install (first time only per simulator)
    echo "  Installing app..."
    cd "$PROJECT_DIR"
    flutter build ios --simulator --release 2>/dev/null || flutter build ios --simulator 2>/dev/null
    xcrun simctl install "$sim_id" build/ios/iphonesimulator/Runner.app 2>/dev/null

    # Launch app
    xcrun simctl launch "$sim_id" com.noodletimer.noodleTimer 2>/dev/null
    sleep 4

    # Screenshot tab 0 (Timer)
    take_screenshot "$sim_id" "$lang_code" "01_timer" "$size_name"

    # Navigate to each tab using accessibility
    # We'll use xcrun simctl for tapping at known coordinates
    # Tab bar is at the bottom - tap each tab

    # Get screen size for coordinate calculation
    sleep 1

    # Tab 2: Analytics (tap 2nd tab icon)
    # Bottom tab bar: 4 items evenly spaced
    # For Pro Max: width ~1290 logical/3 = 430 pts, tab y ~ bottom - 30
    local screen_h=852  # iPhone 17 Pro Max logical height
    local tab_y=$((screen_h - 30))
    local tab_w=98  # ~393/4

    if [[ "$size_name" == "6.1inch" ]]; then
      screen_h=812
      tab_y=$((screen_h - 30))
      tab_w=93
    fi

    # Tap Analytics tab (2nd)
    local analytics_x=$((tab_w + tab_w/2))
    xcrun simctl io "$sim_id" sendkey tap "$analytics_x" "$tab_y" 2>/dev/null || true
    sleep 2
    take_screenshot "$sim_id" "$lang_code" "02_analytics" "$size_name"

    # Tap Encyclopedia tab (3rd)
    local enc_x=$((tab_w * 2 + tab_w/2))
    xcrun simctl io "$sim_id" sendkey tap "$enc_x" "$tab_y" 2>/dev/null || true
    sleep 2
    take_screenshot "$sim_id" "$lang_code" "03_encyclopedia" "$size_name"

    # Tap Settings tab (4th)
    local settings_x=$((tab_w * 3 + tab_w/2))
    xcrun simctl io "$sim_id" sendkey tap "$settings_x" "$tab_y" 2>/dev/null || true
    sleep 2
    take_screenshot "$sim_id" "$lang_code" "04_settings" "$size_name"

    # Terminate app
    xcrun simctl terminate "$sim_id" com.noodletimer.noodleTimer 2>/dev/null || true

    echo "  Done: $lang_code"
  done

  # Shutdown when done
  xcrun simctl shutdown "$sim_id" 2>/dev/null || true
}

echo "Starting screenshot automation..."
echo "Output: $SCREENSHOTS_DIR"
echo ""

# Build for simulator first
cd "$PROJECT_DIR"
echo "Building for simulator..."
flutter build ios --simulator 2>&1 | tail -3

run_for_simulator "$IPHONE_MAX_ID" "6.7inch"
run_for_simulator "$IPHONE_PRO_ID" "6.1inch"

echo ""
echo "=== All screenshots complete! ==="
echo "Location: $SCREENSHOTS_DIR"
find "$SCREENSHOTS_DIR" -name "*.png" | wc -l | xargs -I{} echo "Total: {} screenshots"
