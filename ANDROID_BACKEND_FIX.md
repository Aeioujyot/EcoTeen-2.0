# Android Backend Connection Fix Guide

## Quick Fix Steps

### 1. Start Django Server Properly
Instead of running `python manage.py runserver`, use:
```bash
python manage.py runserver 0.0.0.0:8000
```
This makes the server accessible from all network interfaces.

### 2. For Android Emulator
The emulator should automatically work with `http://10.0.2.2:8000/api/`

### 3. For Physical Android Device
1. Find your computer's IP address:
   ```bash
   # On Mac:
   ifconfig | grep "inet " | grep -v 127.0.0.1
   ```
   
2. Update `NetworkConfig.kt` with your IP:
   ```kotlin
   private val LOCAL_IP_URLS = listOf(
       "http://YOUR_IP_HERE:8000/api/",  // Replace with your actual IP
       // ... other IPs
   )
   ```

3. Make sure your phone and computer are on the same WiFi network

### 4. Test Connection
1. Open the Android app
2. Navigate to the Backend Test Screen (if available in debug menu)
3. Tap "Run Comprehensive Network Test"
4. Check the detailed results to see which URL works

## Common Issues & Solutions

### "Connection Refused" Error
- **Cause**: Django server not running or not accessible
- **Fix**: Run server with `0.0.0.0:8000` not just `localhost:8000`

### "Network Security Policy" Error
- **Cause**: Android blocking HTTP connections
- **Fix**: Already fixed in AndroidManifest.xml with network security config

### "Timeout" Error
- **Cause**: Firewall blocking connections
- **Fix**: 
  - Mac: Check System Preferences > Security & Privacy > Firewall
  - Allow incoming connections to Python

### Physical Device Can't Connect
- **Cause**: Wrong IP or different network
- **Fix**:
  1. Ensure both devices on same WiFi
  2. Use your computer's actual network IP (192.168.x.x)
  3. Test URL in phone's browser first

## Testing Tools

### Use the Backend Test Screen
The app includes a debug screen that:
- Shows current network configuration
- Tests all possible URLs
- Provides detailed error messages
- Confirms successful connections

### Check Logs
Filter Android Studio Logcat by "EcoTeen" to see:
- Which URL is being used
- Request/response details
- Specific error messages

## What I Fixed

1. **Network Security**: Added config to allow HTTP connections
2. **Multiple URLs**: App now tries multiple URLs for better compatibility
3. **Better Logging**: Enhanced error messages and debugging info
4. **Timeout Settings**: Reduced timeouts for faster failure detection
5. **Django Settings**: Added all possible IPs to ALLOWED_HOSTS

## Verification

After fixing, you should see in the logs:
```
EcoTeen: Backend Connection Successful!
EcoTeen: Submission ID: [some-uuid]
EcoTeen: Total emissions: [calculated-value]
```

And in the Django server logs:
```
"POST /api/submit/ HTTP/1.1" 201
```