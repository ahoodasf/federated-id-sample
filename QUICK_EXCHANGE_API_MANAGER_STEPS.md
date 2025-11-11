# Quick Reference: Exchange + API Manager Setup

## 🎯 Goal
Protect your deployed Mule API using API Manager's OAuth JWT policy (instead of code-based validation).

---

## ✅ Step-by-Step UI Guide

### STEP 1: Publish to Exchange

**Option A: From Anypoint Studio (Easiest)**

1. In Studio, right-click project
2. **Anypoint Platform** → **Publish to Exchange**
3. Fill in:
   - Asset Name: `simple-mule-starter`
   - Version: `1.0.0`
   - API Version: `v1`
4. Click **Finish**

**Option B: From Exchange UI**

1. Go to https://anypoint.mulesoft.com/exchange/
2. Click **Publish new asset**
3. Select **REST API**
4. Fill in:
   - Name: `Simple Mule Starter API`
   - Upload the RAML file: `src/main/resources/api/simple-api.raml`
   - Or upload JAR: `target/simple-mule-starter-1.0.0-mule-application.jar`
5. Click **Publish**

---

### STEP 2: Create API Instance in API Manager

1. **Navigate to API Manager**:
   - https://anypoint.mulesoft.com
   - Click **API Manager** (left sidebar)
   - Select Environment: **Sandbox** (or your environment)

2. **Click "Manage API"**:
   - Select **Manage API from Exchange**

3. **Select Your API**:
   - Search: `simple-mule-starter`
   - Click on your API
   - Click **Next**

4. **Configure Basics**:
   - API Name: `Simple Mule Starter API`
   - Asset Version: `1.0.0`
   - API Version: `v1`
   - Managing Type: **Basic Endpoint** ✅ (simpler, no proxy)
   - Click **Next**

5. **Configure Endpoint**:
   - Implementation URI: `https://your-app.cloudhub.io`
     - Replace with YOUR CloudHub URL from Runtime Manager
   - Consumer Endpoint: `https://your-app.cloudhub.io`
   - Click **Save**

---

### STEP 3: Apply OAuth JWT Policy

1. **In API Manager**, click on your API instance

2. **Go to Policies tab**

3. **Click "Apply New Policy"**

4. **Select Policy**:
   - Search: `OpenID Connect OAuth 2.0 Token Enforcement`
   - Or: `OAuth 2.0 Token Validation`
   - Click on it, then **Configure Policy**

5. **Configure Policy Settings**:

   **JWT Origin:**
   - ✅ HTTP Bearer Authentication Header

   **Token Validation Method:**
   - ✅ JWT Validation using JWKS

   **JWKS URL:**
   ```
   https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/keys
   ```

   **JWT Claims Validations** (Click "+ Add validation"):
   
   Validation 1:
   - Claim: `iss`
   - Must: `Equal`
   - Value: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697`
   
   Validation 2:
   - Claim: `aud`
   - Must: `Equal`
   - Value: `api://graph`

   **Expose Headers:**
   - ✅ Check this box (to pass token info to your app)

   **Method & Resource Conditions:**
   - Leave empty to protect ALL endpoints
   - Or specify: `/api/protected` to protect only that endpoint

6. **Click "Apply"**

7. **Wait for status**: "Applied" ✅

---

### STEP 4: Test Your Protected API

**Test 1: Without Token (Should Fail)**

```bash
curl https://your-app.cloudhub.io/api/protected
```

Expected: **401 Unauthorized**

---

**Test 2: Get Token from Okta**

```bash
curl -X POST \
  'https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/token' \
  -H 'Content-Type: application/x-www-form-urlencoded' \
  -u 'YOUR_CLIENT_ID:YOUR_CLIENT_SECRET' \
  -d 'grant_type=client_credentials&scope=read write'
```

Copy the `access_token`

---

**Test 3: With Token (Should Succeed)**

```bash
curl https://your-app.cloudhub.io/api/protected \
  -H 'Authorization: Bearer YOUR_TOKEN_HERE'
```

Expected: **200 OK** with JSON response

---

## 📋 What You Need Before Starting

From Okta:
- ✅ Client ID
- ✅ Client Secret
- ✅ JWKS URL (already in config: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/keys`)
- ✅ Issuer URL (already in config: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697`)

From Runtime Manager:
- ✅ Your deployed app URL (CloudHub or RTF)

---

## 🔧 Alternative: Using Proxy Instead of Basic Endpoint

If you want API Manager to create a proxy (more control):

**In Step 2, Configure:**
- Managing Type: **Endpoint with Proxy** ✅
- Implementation URI: `https://your-app.cloudhub.io`
- Path: `/`
- Proxy deployment: Choose CloudHub or RTF
- Click **Deploy**

**Benefits:**
- Centralized proxy management
- Can route to multiple backends
- More policy options

**Drawbacks:**
- Additional deployment step
- Extra latency from proxy layer

---

## 🎨 Visual Flow

```
Client Request
    ↓
    ↓ (with Authorization: Bearer <token>)
    ↓
API Manager / Gateway
    ↓
    ↓ (Validates JWT token)
    ↓ (Checks signature, expiry, claims)
    ↓
    ↓ (If valid, injects headers)
    ↓
Your Mule App (CloudHub)
    ↓
    ↓ (No validation needed!)
    ↓ (Just process the request)
    ↓
Response
```

---

## 🚀 Benefits of This Approach

✅ **No validation code in Mule app** - cleaner code
✅ **Centralized security** - manage policies in one place
✅ **Easy updates** - change policies without redeploying
✅ **Analytics** - view API usage in API Manager
✅ **Multiple policies** - add rate limiting, IP whitelist, etc.
✅ **Reusable** - apply same policy to multiple APIs

---

## 📊 After Setup - View in API Manager

Once configured, you can:
- View request analytics
- See policy violations
- Monitor response times
- Check SLA compliance
- Download reports

**Navigate to**: API Manager → Your API → Analytics

---

## Common Issues

### ❌ Policy shows "Applying" forever
- Check environment connectivity
- Verify endpoint URL is correct
- Check if app is running in Runtime Manager

### ❌ Still getting 401 with valid token
- Verify JWKS URL is accessible
- Check issuer claim matches exactly
- Verify audience claim matches your token
- Check token hasn't expired

### ❌ Can't find my API in Exchange
- Verify publish was successful
- Check correct organization is selected
- Try refreshing Exchange page

---

## Next Steps

After setting up:

1. ✅ Remove JWT validation code from your Mule app
2. ✅ Add rate limiting policy (optional)
3. ✅ Set up alerts for policy violations
4. ✅ Configure SLA tiers for different clients
5. ✅ Add CORS policy if needed for web clients

---

## Need Help?

- **Full detailed guide**: See `API_MANAGER_SETUP_GUIDE.md`
- **RAML specification**: Located at `src/main/resources/api/simple-api.raml`
- **Okta setup**: See `OAUTH_SETUP_GUIDE.md`

That's it! Your API is now protected with OAuth JWT validation managed by API Manager! 🎉

