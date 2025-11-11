# Quick OAuth Testing Guide

## Your Current Setup ✅

Based on your `config.yaml`:
- **Okta Domain**: `trial-1599626.okta.com`
- **Authorization Server**: `ausx42d5z5MjVMhlA697`
- **Audience**: `api://graph`
- **Issuer**: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697`

---

## Step 1: Get Your OAuth Token

### Option A: Using Postman (Recommended)

1. **Create New Request**:
   - Method: **POST**
   - URL: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/token`

2. **Authorization Tab**:
   - Type: **Basic Auth**
   - Username: `<Your Okta Client ID>`
   - Password: `<Your Okta Client Secret>`

3. **Body Tab**:
   - Select: **x-www-form-urlencoded**
   - Add:
     - `grant_type` = `client_credentials`
     - `scope` = `read write` (or whatever scopes you've configured)

4. **Click Send** → Copy the `access_token` from response

### Option B: Using cURL

```bash
curl -X POST \
  'https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/token' \
  -H 'Content-Type: application/x-www-form-urlencoded' \
  -u 'YOUR_CLIENT_ID:YOUR_CLIENT_SECRET' \
  -d 'grant_type=client_credentials&scope=read write'
```

---

## Step 2: Test Your API Endpoints

### Test 1: Health Check (No Auth Required) ✅

```bash
curl -X GET http://localhost:8081/api/health
```

**Expected Response** (200 OK):
```json
{
  "status": "UP",
  "application": "Simple Mule Starter with OAuth",
  "version": "1.0.0",
  "timestamp": "2025-11-07T..."
}
```

---

### Test 2: Protected Endpoint (Without Token) ❌

```bash
curl -X GET http://localhost:8081/api/protected
```

**Expected Response** (401 Unauthorized):
```json
{
  "status": "Error",
  "message": "Unauthorized - Invalid or missing token",
  "timestamp": "2025-11-07T..."
}
```

---

### Test 3: Protected Endpoint (With Token) ✅

```bash
curl -X GET http://localhost:8081/api/protected \
  -H 'Authorization: Bearer YOUR_ACCESS_TOKEN_HERE'
```

**Expected Response** (200 OK):
```json
{
  "status": "Success",
  "message": "Request processed successfully",
  "timestamp": "2025-11-07T...",
  "user": "...",
  "clientId": "..."
}
```

---

## Step 3: Check Console Logs

When you send a request with a valid token, you should see in your Anypoint Studio console:

```
========================================
Received request to protected endpoint
========================================
Step 1: Extracting JWT token from Authorization header
✓ JWT Token extracted: eyJraWQiOi...
Step 2: Decoding JWT token payload
✓ JWT token decoded successfully
Step 3: Logging JWT token details
========================================
JWT TOKEN DETAILS:
========================================
Issuer (iss):     https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697
Subject (sub):    0oa...
Audience (aud):   api://graph
Client ID (cid):  0oa...
Scopes (scp):     read, write
Issued At (iat):  1699363200
Expires At (exp): 1699366800
========================================
✓ Request completed successfully
```

---

## Postman Collection Setup

### Create Environment in Postman:

1. Click **Environments** → **New Environment**
2. Name: **Mule Local**
3. Add variables:

| Variable | Value | Type |
|----------|-------|------|
| `baseUrl` | `http://localhost:8081` | default |
| `oktaDomain` | `trial-1599626.okta.com` | default |
| `authServer` | `ausx42d5z5MjVMhlA697` | default |
| `clientId` | `YOUR_CLIENT_ID` | secret |
| `clientSecret` | `YOUR_CLIENT_SECRET` | secret |
| `accessToken` | (empty - auto-populated) | default |

### Save These Requests:

#### 1. Get Token
- **Name**: `Get OAuth Token`
- **Method**: POST
- **URL**: `https://{{oktaDomain}}/oauth2/{{authServer}}/v1/token`
- **Auth**: Basic Auth with `{{clientId}}` and `{{clientSecret}}`
- **Body**: `grant_type=client_credentials&scope=read write`

**Test Script** (to save token):
```javascript
if (pm.response.code === 200) {
    const jsonData = pm.response.json();
    pm.environment.set("accessToken", jsonData.access_token);
    console.log("Token saved to environment");
}
```

#### 2. Health Check
- **Name**: `Health Check`
- **Method**: GET
- **URL**: `{{baseUrl}}/api/health`
- **Auth**: No Auth

#### 3. Protected Endpoint
- **Name**: `Protected API`
- **Method**: GET
- **URL**: `{{baseUrl}}/api/protected`
- **Auth**: Bearer Token with `{{accessToken}}`

---

## Common Issues

### ❌ "401 Unauthorized"
**Causes:**
- Missing Authorization header
- Wrong token format (must be `Bearer <token>`)
- Expired token (get a new one)
- Extra spaces or newlines in token

**Fix:** 
- Double-check header format
- Get fresh token
- Make sure it's `Authorization: Bearer <token>`

### ❌ "Invalid client credentials"
**Causes:**
- Wrong Client ID or Secret
- Credentials not in Basic Auth format
- Wrong Okta domain/authorization server

**Fix:**
- Verify credentials in Okta console
- Check you're using Basic Auth in Postman
- Verify authorization server ID: `ausx42d5z5MjVMhlA697`

### ❌ "Connection refused"
**Causes:**
- Mule app not running
- Wrong port

**Fix:**
- Check Anypoint Studio console for "Mule is up and kicking"
- Verify port 8081 is not in use by another app

---

## Next Steps for Production

Your current implementation:
- ✅ Extracts JWT token
- ✅ Decodes JWT payload
- ⚠️ **Does NOT validate signature** (development only!)

For production, you should:
1. **Add signature validation** using Okta's JWKS endpoint
2. **Validate token expiration**
3. **Validate issuer and audience**
4. **Check scopes/permissions**

Would you like me to upgrade your implementation to add proper JWT validation?

---

## Testing Checklist

- [ ] Mule app running on port 8081
- [ ] Can access `/api/health` without token
- [ ] `/api/protected` returns 401 without token
- [ ] Can get OAuth token from Okta
- [ ] `/api/protected` returns 200 with valid token
- [ ] Console shows decoded JWT details
- [ ] Token expires after configured time (default 1 hour)

---

## Quick Reference

**Get Token URL:**
```
https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/token
```

**Test URLs:**
```
http://localhost:8081/api/health       (no auth)
http://localhost:8081/api/protected    (requires auth)
```

**Auth Header Format:**
```
Authorization: Bearer eyJraWQiOi...
```

That's it! You're all set to test OAuth protection on your API. 🚀

