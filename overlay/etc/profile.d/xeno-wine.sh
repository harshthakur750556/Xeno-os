# Xeno OS — Windows compatibility defaults
export WINEESYNC="${WINEESYNC:-1}"
export WINEFSYNC="${WINEFSYNC:-1}"
# Prefer Wayland when available; apps can override
export WINE_VK_USE_WSI="${WINE_VK_USE_WSI:-1}"
