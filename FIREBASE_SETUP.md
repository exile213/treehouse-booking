# Firebase Setup Instructions

## ⚠️ IMPORTANT: Configure Firebase First!

If you're seeing errors like "YOUR_WEB_API_KEY" or "400 Bad Request", it means Firebase is not properly configured.

## Step-by-Step Firebase Configuration

### Option 1: Using FlutterFire CLI (Recommended)

1. **Install FlutterFire CLI:**
   ```bash
   dart pub global activate flutterfire_cli
   ```

2. **Navigate to your project:**
   ```bash
   cd booking_tree
   ```

3. **Run FlutterFire configure:**
   ```bash
   flutterfire configure
   ```

4. **Follow the prompts:**
   - Select your Firebase project
   - Select platforms (Android, iOS, Web, etc.)
   - This will automatically update `lib/firebase_options.dart`

5. **Verify configuration:**
   - Open `lib/firebase_options.dart`
   - Check that all `YOUR_*` placeholders are replaced with actual values

### Option 2: Manual Configuration

If FlutterFire CLI doesn't work, you can manually configure:

1. **Get Firebase credentials from Firebase Console:**
   - Go to [Firebase Console](https://console.firebase.google.com)
   - Select your project
   - Click the gear icon ⚙️ → Project Settings
   - Scroll down to "Your apps" section

2. **For Android:**
   - Click on Android app (or add if not exists)
   - Copy the values from `google-services.json` or the config:
     - `apiKey`
     - `appId`
     - `messagingSenderId`
     - `projectId`
     - `storageBucket`

3. **For iOS:**
   - Click on iOS app
   - Copy values from `GoogleService-Info.plist`

4. **For Web:**
   - Click on Web app (</> icon)
   - Copy the config values

5. **Update `lib/firebase_options.dart`:**
   - Replace all `YOUR_*` placeholders with actual values
   - Make sure `projectId` matches across all platforms

## Verify Configuration

After configuration, check:

1. **No placeholder values:**
   - Open `lib/firebase_options.dart`
   - Search for "YOUR_" - should find nothing

2. **Test the app:**
   ```bash
   flutter run
   ```

3. **Try registration:**
   - Should work without "400 Bad Request" error

## Common Issues

### Issue: "YOUR_WEB_API_KEY" error
**Solution:** Run `flutterfire configure` or manually update `firebase_options.dart`

### Issue: "400 Bad Request"
**Solution:** 
- Check Firebase Authentication is enabled in Firebase Console
- Verify API keys are correct
- Check Email/Password sign-in method is enabled

### Issue: "Firebase app not initialized"
**Solution:**
- Make sure `firebase_options.dart` has real values
- Restart the app after configuration

## Security Rules Setup

### Realtime Database Rules:
```json
{
  "rules": {
    ".read": "auth != null",
    ".write": "auth != null"
  }
}
```

### Firestore Rules:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Enable Authentication Methods

1. Go to Firebase Console → Authentication → Sign-in method
2. Enable:
   - ✅ Email/Password
   - ✅ Google (optional, for Google Sign-in)

## Configure Google Sign-In for Web

If you want to use Google Sign-In on web, you need to add the OAuth 2.0 Client ID to your `web/index.html` file:

### Step 1: Get Your Web OAuth Client ID

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project
3. Click the gear icon ⚙️ → **Project Settings**
4. Scroll down to **Your apps** section
5. Click on your **Web app** (</> icon)
6. Scroll down to find the **OAuth 2.0 Client ID** (it looks like: `YOUR_PROJECT_ID.apps.googleusercontent.com`)

**Alternative method:**
- Go to [Google Cloud Console](https://console.cloud.google.com)
- Select your Firebase project
- Navigate to **APIs & Services** → **Credentials**
- Find your **OAuth 2.0 Client ID** for Web application

### Step 2: Add the Client ID to web/index.html

1. Open `web/index.html` in your project
2. Find the commented-out meta tag (around line 28):
   ```html
   <!-- <meta name="google-signin-client_id" content="YOUR_WEB_CLIENT_ID.apps.googleusercontent.com"> -->
   ```
3. Uncomment it and replace `YOUR_WEB_CLIENT_ID` with your actual Client ID:
   ```html
   <meta name="google-signin-client_id" content="YOUR_PROJECT_ID.apps.googleusercontent.com">
   ```
4. Save the file
5. Restart your Flutter app

### Example

If your Client ID is `651751295679-abc123xyz.apps.googleusercontent.com`, your meta tag should look like:
```html
<meta name="google-signin-client_id" content="651751295679-abc123xyz.apps.googleusercontent.com">
```

### Verify It's Working

After adding the Client ID:
1. Restart your Flutter app
2. Try clicking "Sign in with Google" on the login screen
3. You should see the Google Sign-In popup (not an error message)

### Common Issues

**Issue: "Google Sign-In web client ID not configured"**
- **Solution:** Make sure you've uncommented the meta tag and added your actual Client ID
- Make sure there are no extra spaces or typos in the Client ID
- Restart your app after making changes

**Issue: "ClientID not set" error**
- **Solution:** Double-check that the meta tag is in the `<head>` section of `web/index.html`
- Verify the Client ID format is correct (should end with `.apps.googleusercontent.com`)

## Next Steps

After Firebase is configured:
1. Run `flutter pub get`
2. Run `flutter run`
3. Test registration
4. Test all features

---

**Need Help?**
- Check Firebase Console for errors
- Verify all services are enabled
- Make sure security rules are published




