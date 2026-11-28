#!/bin/bash
# Verify the signed helper inside the actual app, including the ID used for XPC lookup.
set -euo pipefail
app="$1"
service="$app/Contents/XPCServices/macshotOCR.xpc"
codesign --verify --strict "$service"
codesign -d --entitlements - --xml "$service" | python3 -c '
import plistlib, sys
from pathlib import Path
entitlements = plistlib.loads(sys.stdin.buffer.read())
security = {k: v for k, v in entitlements.items() if k.startswith("com.apple.security.")}
if security != {"com.apple.security.app-sandbox": True}:
    sys.exit("OCR service must have only the app sandbox entitlement")
def identifier(bundle):
    return plistlib.loads((Path(bundle) / "Contents/Info.plist").read_bytes())["CFBundleIdentifier"]
if identifier(sys.argv[2]) != identifier(sys.argv[1]) + ".ocr":
    sys.exit("OCR service does not belong to this app")
' "$app" "$service"
