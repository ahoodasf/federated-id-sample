# OAuth JWT Token Setup Guide - Step by Step (UI)

This guide will walk you through protecting your Mule API with OAuth 2.0 JWT tokens using Okta (or any OAuth provider).

## Part 1: Set Up OAuth Provider (Okta Example)

### Step 1: Create Okta Account (Free Developer Account)

1. Go to https://developer.okta.com/signup/
2. Fill in your details:
   - **Email**: your email
   - **First Name**: your first name
   - **Last Name**: your last name
   - **Country**: select your country
3. Click **Sign Up**
4. Check your email and verify your account
5. Your Okta domain will be something like: `dev-123456.okta.com`
6. **Save this domain** - you'll need it!

### Step 2: Create an OAuth Application in Okta

1. **Login to Okta Admin Console**:
   - Go to your Okta domain (e.g., `https://dev-123456-admin.okta.com`)
   - Login with your credentials

2. **Navigate to Applications**:
   - In the left sidebar, click **Applications** → **Applications**

3. **Create New App Integration**:
   - Click **Create App Integration** button
   - Select:
     - **Sign-in method**: ✅ **API Services** (for machine-to-machine)
     - Click **Next**

4. **Configure App Settings**:
   - **App integration name**: `Mule API Client`
   - Click **Save**

5. **Get Your Credentials**:
   - After saving, you'll see:
     - **Client ID**: (copy this)
     - **Client Secret**: (copy this - click to reveal)
   - **Save these credentials securely!**

### Step 3: Create Custom Authorization Server (Optional but Recommended)

1. **Navigate to Authorization Servers**:
   - In the left sidebar, click **Security** → **API**
   - Click **Authorization Servers** tab

2. **Use Default or Create New**:
   - You can use the **default** authorization server
   - Or click **Add Authorization Server** to create a custom one:
     - **Name**: `Mule API Server`
     - **Audience**: `api://mule-api`
     - **Description**: `Authorization server for Mule APIs`
     - Click **Save**

3. **Note Your Authorization Server Details**:
   - **Issuer URI**: Will be something like `https://dev-123456.okta.com/oauth2/default`
   - **Metadata URI**: `https://dev-123456.okta.com/oauth2/default/.well-known/oauth-authorization-server`
   - **Save these URLs!**

### Step 4: Configure Scopes

1. **In Your Authorization Server**:
   - Click on your authorization server name
   - Go to **Scopes** tab
   - Click **Add Scope**

2. **Create Scopes for Your API**:
   - **Name**: `read`
     - **Description**: `Read access to protected resources`
     - Click **Create**
   
   - **Name**: `write`
     - **Description**: `Write access to protected resources`
     - Click **Create**

### Step 5: Test Getting a Token (From Okta UI)

1. **Get a Test Token**:
   - Go to **Security** → **API** → Your Authorization Server
   - Click **Token Preview** tab
   - Configure:
     - **OAuth/OIDC client**: Select your `Mule API Client`
     - **Grant type**: `Client Credentials`
     - **Scopes**: Select `read`, `write`
   - Click **Preview Token**
   - Copy the **Access Token** - you'll use this for testing!

---

## Part 2: Configure Your Mule Application

### Step 6: Update Configuration File

1. **Open `config.yaml` in your project**:
   - Location: `src/main/resources/config.yaml`

2. **Add Your OAuth Configuration**:

```yaml
http:
  host: "0.0.0.0"
  port: "8081"

okta:
  domain: "dev-123456.okta.com"  # Replace with YOUR Okta domain (without https://)
  issuer: "https://dev-123456.okta.com/oauth2/default"  # Replace with YOUR issuer URI
  audience: "api://default"  # Replace if you changed the audience
  clientId: "YOUR_CLIENT_ID"  # From Step 2
  clientSecret: "YOUR_CLIENT_SECRET"  # From Step 2
```

3. **Save the file**

### Step 7: Update Mule Flow for Proper JWT Validation

Your current implementation does basic token decoding. For production, you need proper validation.

**Option A: Keep Current Simple Validation** (for development/testing)
- Your current code extracts and decodes the JWT
- ⚠️ **WARNING**: It doesn't validate the signature - only use for development!

**Option B: Add Proper JWT Validation** (recommended for production)
- I can help you add the MuleSoft OAuth Module for proper validation
- Would you like me to update the code?

---

## Part 3: Deploy and Test

### Step 8: Deploy Your Application

1. **In Anypoint Studio**:
   - Right-click on your project
   - Select **Run As** → **Mule Application**
   - Wait for the application to start
   - Look for: `Mule is up and kicking`

2. **Verify Endpoints Are Running**:
   - You should see in logs:
     ```
     HTTP Listener ready on 0.0.0.0:8081
     ```

### Step 9: Test Health Endpoint (Unsecured)

1. **Open Postman** (or any API client)

2. **Create a New Request**:
   - **Method**: GET
   - **URL**: `http://localhost:8081/api/health`
   - Click **Send**

3. **Expected Response** (200 OK):
```json
{
    "status": "UP",
    "application": "Simple Mule Starter with OAuth",
    "version": "1.0.0",
    "timestamp": "2025-11-07T12:00:00Z"
}
```

### Step 10: Test Protected Endpoint (Without Token)

1. **Create a New Request in Postman**:
   - **Method**: GET
   - **URL**: `http://localhost:8081/api/protected`
   - Click **Send**

2. **Expected Response** (401 Unauthorized):
```json
{
    "status": "Error",
    "message": "Unauthorized - Invalid or missing token",
    "timestamp": "2025-11-07T12:00:00Z"
}
```

3. **✅ This confirms your API is protected!**

### Step 11: Get OAuth Token via Postman

1. **Create a New Request in Postman**:
   - **Method**: POST
   - **URL**: `https://dev-123456.okta.com/oauth2/default/v1/token`
     - Replace `dev-123456` with your Okta domain
     - Replace `default` if you used a custom authorization server

2. **Configure Headers**:
   - Go to **Headers** tab
   - Add: `Content-Type: application/x-www-form-urlencoded`

3. **Configure Authorization**:
   - Go to **Authorization** tab
   - **Type**: Select `Basic Auth`
   - **Username**: Paste your Client ID
   - **Password**: Paste your Client Secret

4. **Configure Body**:
   - Go to **Body** tab
   - Select **x-www-form-urlencoded**
   - Add parameters:
     - `grant_type`: `client_credentials`
     - `scope`: `read write`

5. **Send the Request**

6. **Expected Response** (200 OK):
```json
{
    "token_type": "Bearer",
    "expires_in": 3600,
    "access_token": "eyJraWQiOiJ...(long JWT token)...",
    "scope": "read write"
}
```

7. **Copy the `access_token` value** (the long JWT string)

### Step 12: Test Protected Endpoint (With Token)

1. **Create a New Request in Postman**:
   - **Method**: GET
   - **URL**: `http://localhost:8081/api/protected`

2. **Add Authorization Header**:
   - Go to **Headers** tab
   - Add header:
     - **Key**: `Authorization`
     - **Value**: `Bearer eyJraWQiOiJ...(paste your token here)...`
     - Make sure to include `Bearer ` before the token!

3. **Send the Request**

4. **Expected Response** (200 OK):
```json
{
    "status": "Success",
    "message": "Request processed successfully",
    "timestamp": "2025-11-07T12:00:00Z",
    "user": "0oa...",
    "clientId": "0oa..."
}
```

5. **Check Your Console Logs** - you should see:
```
========================================
JWT TOKEN DETAILS:
========================================
Issuer (iss):     https://dev-123456.okta.com/oauth2/default
Subject (sub):    0oa...
Audience (aud):   api://default
Client ID (cid):  0oa...
Scopes (scp):     read, write
Issued At (iat):  1699363200
Expires At (exp): 1699366800
========================================
```

6. **✅ Success! Your API is now protected with OAuth!**

---

## Part 4: Using Postman Collections (Easier Testing)

### Step 13: Save Postman Collection

1. **In Postman, create a Collection**:
   - Click **Collections** → **Create Collection**
   - Name it: `Mule OAuth API`

2. **Add Environment Variables**:
   - Click **Environments** → **Create Environment**
   - Name: `Mule Local`
   - Variables:
     - `baseUrl`: `http://localhost:8081`
     - `oktaDomain`: `dev-123456.okta.com`
     - `clientId`: `(your client id)`
     - `clientSecret`: `(your client secret)`
     - `accessToken`: `(leave empty - will be set automatically)`

3. **Create Pre-request Script** (to auto-get token):
   - In your protected endpoint request
   - Go to **Pre-request Script** tab
   - Add this script:

```javascript
// Get token if not already set or expired
pm.sendRequest({
    url: `https://${pm.environment.get("oktaDomain")}/oauth2/default/v1/token`,
    method: 'POST',
    header: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Authorization': 'Basic ' + btoa(pm.environment.get("clientId") + ":" + pm.environment.get("clientSecret"))
    },
    body: {
        mode: 'urlencoded',
        urlencoded: [
            {key: 'grant_type', value: 'client_credentials'},
            {key: 'scope', value: 'read write'}
        ]
    }
}, function (err, response) {
    if (err) {
        console.log(err);
    } else {
        const jsonResponse = response.json();
        pm.environment.set("accessToken", jsonResponse.access_token);
    }
});
```

4. **Now your requests will automatically get fresh tokens!**

---

## Troubleshooting

### Issue: "Unauthorized - Invalid or missing token"

**Check:**
- ✅ Authorization header is included
- ✅ Header format is: `Authorization: Bearer <token>`
- ✅ Token hasn't expired (tokens expire after 1 hour by default)
- ✅ No extra spaces around the token

### Issue: "Invalid client credentials" when getting token

**Check:**
- ✅ Client ID is correct
- ✅ Client Secret is correct
- ✅ Using Basic Auth with Postman
- ✅ Okta domain is correct in the URL

### Issue: Token works but shows "N/A" in logs

**Check:**
- ✅ Token is from the correct Okta domain
- ✅ Authorization server is configured correctly
- ✅ Scopes are properly set up

---

## Next Steps

### For Production Deployment:

1. **Add Proper JWT Signature Validation**:
   - Use MuleSoft's OAuth Module
   - Validate against Okta's JWKS endpoint
   - I can help you implement this!

2. **Secure Your Configuration**:
   - Move credentials to Secure Properties
   - Use environment variables
   - Never commit credentials to git

3. **Add More Security**:
   - Rate limiting
   - IP whitelisting
   - Scope validation
   - Token expiration checks

Would you like me to:
1. **Update your Mule flow to add proper JWT signature validation?**
2. **Add secure properties configuration?**
3. **Create Postman collection files you can import?**

Let me know what you'd like to tackle next!

