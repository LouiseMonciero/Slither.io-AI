# Pull Request: Fix Dockerfile for Modern Systems & Add ARM64 Support

## Summary

This PR modernizes the Dockerfile to fix several broken dependencies and adds support for ARM64 architecture (Apple Silicon Macs).

## Problems Fixed

### 1. ❌ Google Chrome Installation Fails
**Error:** `E: Unable to locate package google-chrome-stable`

**Cause:** The `apt-key add` method is deprecated in modern Ubuntu versions.

**Fix:** Updated to use the modern GPG keyring approach:
```dockerfile
wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /usr/share/keyrings/google-chrome-keyring.gpg
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome-keyring.gpg] ..." > /etc/apt/sources.list.d/google-chrome.list
```

### 2. ❌ TigerVNC Download Fails
**Error:** `404 Not Found` when downloading from bintray.com

**Cause:** Bintray was permanently shut down in May 2021.

**Fix:** Replaced with Ubuntu's packaged TigerVNC:
```dockerfile
apt-get install -y tigervnc-standalone-server tigervnc-common
```

### 3. ❌ ChromeDriver Download Fails
**Error:** Old endpoint `chromedriver.storage.googleapis.com/LATEST_RELEASE` is deprecated

**Fix:** Updated to use the new Chrome for Testing API for amd64, and Ubuntu's chromium-chromedriver package for arm64.

### 4. ❌ No ARM64 (Apple Silicon) Support
**Error:** `E: Unable to locate package google-chrome-stable` on ARM Macs

**Cause:** Google Chrome is not available for ARM64 Linux.

**Fix:** Added architecture detection that installs:
- **amd64:** Google Chrome + ChromeDriver (original behavior)
- **arm64:** Chromium + chromium-chromedriver (compatible alternative)

A symlink ensures scripts calling `google-chrome` work on both architectures.

### 5. ⚠️ Unpinned Base Image
**Issue:** `FROM ubuntu` could break builds when Ubuntu releases a new version.

**Fix:** Pinned to `FROM ubuntu:22.04` for reproducible builds.

## Changes Made

| File | Change |
|------|--------|
| `Dockerfile` | Complete modernization with multi-arch support |
| `README.md` | Updated supported systems table, added changelog |

## Backward Compatibility

**100% backward compatible** - All original functionality preserved:
- Same `docker build` and `docker run` commands
- Same VNC server setup process
- Same Python/Selenium workflow
- Original commented-out lines preserved for reference

## Testing

Tested on:
- [x] macOS ARM64 (Apple Silicon M1/M2/M3)
- [ ] Linux amd64 (Intel/AMD) - *architecture detection logic included*

## How to Test

```bash
# Build the image
docker build -t slitherio .

# Run the container
docker run --name=slither -v $(pwd):/home/apps -p 5005:5005 -p 5900:5900 -it --rm --user apps --privileged slitherio bash -l

# Inside container
export DISPLAY=:0
vncserver :0
python3 remote.py
```
