# Microsoft Graph API Integration Guide

Complete guide for integrating Microsoft Graph API with your Mule application using Okta federation and Workload Identity Federation.

---

## 🎯 Overview

This integration allows your Mule API to:
1. Accept **Okta-issued JWT tokens**
2. **Exchange** them for Microsoft tokens using Workload Identity Federation
3. **Call Microsoft Graph API** with the exchanged token
4. Return data from your **Azure Entra ID tenant**

---

## 🏗️ Architecture

```
┌─────────────┐
│   Client    │
└──────┬──────┘
       │ 1. Request with Okta token
       │ Authorization: Bearer <okta-jwt>
       ↓
┌──────────────────────────┐
│   Your Mule API          │
│   (simple-starter-app)   │
└──────┬───────────────────┘
       │ 2. Extract Okta token
       ↓
┌──────────────────────────┐
│   Azure Token Endpoint   │
│   POST /oauth2/v2.0/token│
└──────┬───────────────────┘
       │ 3. Validate via federated credential
       │    - Check Okta is trusted ✅
       │    - Validate token with Okta ✅
       │ 4. Issue Microsoft token
       ↓
┌──────────────────────────┐
│   Microsoft Graph API    │
│   graph.microsoft.com    │
└──────┬───────────────────┘
       │ 5. Return data
       ↓
┌─────────────┐
│   Client    │ ← 6. User data returned
└─────────────┘
```

---

## 📋 Prerequisites

### Services Required:

1. ✅ **Okta Account**
   - Authorization Server configured
   - OAuth client created
   - Client ID & Secret

2. ✅ **Azure Subscription**
   - Entra ID (Azure AD) access
   - App Registration created
   - Admin permissions to grant consent

3. ✅ **Mule Runtime**
   - Version 4.9.0+
   - Java 17
   - CloudHub or on-premises

---

## 🔧 Setup Instructions

### Part 1: Azure Entra ID Configuration

#### Step 1: Create App Registration

1. **Go to Azure Portal**: https://portal.azure.com
2. **Navigate to**: Entra ID → App registrations
3. **Click**: New registration
4. **Fill in**:
   - Name: `Mule Graph API Integration`
   - Supported account types: Single tenant
   - Redirect URI: (leave empty)
5. **Click**: Register
6. **Copy**:
   - **Application (client) ID**: `708e0bdc-88e1-4c71-a14e-08f677fa09a4`
   - **Directory (tenant) ID**: `3c7f3dbd-6321-4c10-bf89-feabfba9fc8e`

#### Step 2: Create Client Secret

1. **In your app**: Certificates & secrets
2. **Click**: New client secret
3. **Description**: `Mule API Secret`
4. **Expires**: 24 months (or your policy)
5. **Click**: Add
6. **Copy the secret value immediately** (you can't see it again!)

#### Step 3: Configure Federated Identity Credential

This is the KEY step that enables Okta-Azure federation!

1. **In your app**: Certificates & secrets → Federated credentials
2. **Click**: Add credential
3. **Fill in**:
   - **Federated credential scenario**: Other issuer
   - **Issuer**: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697`
     - ⚠️ Use YOUR Okta authorization server URL
   - **Subject identifier**: `0oax3zs7uwi2GRHZx697`
     - ⚠️ Use YOUR Okta client ID (from `sub` claim in JWT)
   - **Audience**: `api://graph`
     - ⚠️ Must match the `aud` claim in your Okta token
   - **Name**: `okta-mule-federation`
   - **Description**: `Okta federation for Mule device management`
4. **Click**: Add

**What this does**: Tells Azure to trust tokens from your Okta authorization server when the subject matches your Okta client ID.

#### Step 4: Add Graph API Permissions

1. **In your app**: API permissions
2. **Click**: Add a permission
3. **Select**: Microsoft Graph
4. **Select**: Application permissions (NOT Delegated)
5. **Search and add**:
   - ✅ `User.Read.All` - Read all users' full profiles
   - ✅ `User.ReadBasic.All` - Read all users' basic profiles (alternative)
   - ✅ `Directory.Read.All` - Read directory data (optional, for more access)
6. **Click**: Add permissions

#### Step 5: Grant Admin Consent ⚠️ CRITICAL!

1. **Click**: Grant admin consent for [Your Organization]
2. **Confirm**: Yes
3. **Verify**: All permissions show green checkmarks (✅) in Status column

**Without this step, Graph API will return 403 Forbidden!**

---

### Part 2: Okta Configuration

Your Okta should already be configured, but verify:

#### Verify Authorization Server:

1. **Okta Admin Console** → Security → API → Authorization Servers
2. **Your server**: `ausx42d5z5MjVMhlA697`
3. **Settings**:
   - Issuer: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697`
   - Audience: `api://graph`

#### Verify OAuth Client:

1. **Applications** → Your OAuth client
2. **Grant type**: Client Credentials enabled
3. **Note**:
   - Client ID: `0oax3zs7uwi2GRHZx697`
   - Client Secret: (keep secure)

#### Create/Verify Scope:

1. **Authorization Server** → Scopes
2. **Add scope**:
   - Name: `graph_api_access`
   - Description: `Access to Microsoft Graph API via federation`

---

### Part 3: Mule Application Configuration

#### Update config.yaml:

```yaml
# HTTP Listener Configuration
http:
  host: "0.0.0.0"
  port: "8081"

# Okta OAuth Configuration
okta:
  domain: "trial-1599626.okta.com"
  issuer: "https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697"
  jwksUri: "https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/keys"
  audience: "api://graph"

# Microsoft Entra ID (Azure AD) Configuration
microsoft:
  tenantId: "3c7f3dbd-6321-4c10-bf89-feabfba9fc8e"
  clientId: "708e0bdc-88e1-4c71-a14e-08f677fa09a4"
  clientSecret: "YOUR_AZURE_CLIENT_SECRET"
  tokenEndpoint: "https://login.microsoftonline.com/3c7f3dbd-6321-4c10-bf89-feabfba9fc8e/oauth2/v2.0/token"
  jwksUri: "https://login.microsoftonline.com/3c7f3dbd-6321-4c10-bf89-feabfba9fc8e/discovery/v2.0/keys"
  issuer: "https://login.microsoftonline.com/3c7f3dbd-6321-4c10-bf89-feabfba9fc8e/v2.0"
```

**Replace**:
- `YOUR_AZURE_CLIENT_SECRET` with the secret from Step 2
- All IDs with your actual values

---

## 🧪 Testing the Integration

### Test 1: Get Okta Token

```bash
curl -X POST \
  'https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/token' \
  -H 'Content-Type: application/x-www-form-urlencoded' \
  -u 'YOUR_OKTA_CLIENT_ID:YOUR_OKTA_CLIENT_SECRET' \
  -d 'grant_type=client_credentials&scope=graph_api_access'
```

**Expected Response:**
```json
{
  "token_type": "Bearer",
  "expires_in": 3600,
  "access_token": "eyJraWQiOiJ...",
  "scope": "graph_api_access"
}
```

**Copy the `access_token`**

### Test 2: Decode Your Token (Optional)

Go to https://jwt.io and paste your token to verify:

```json
{
  "iss": "https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697",
  "aud": "api://graph",
  "sub": "0oax3zs7uwi2GRHZx697",
  "scp": ["graph_api_access"]
}
```

**Verify**: `iss`, `aud`, and `sub` match your Azure federated credential!

### Test 3: Call Graph API via Your Mule API

```bash
curl http://localhost:8081/api/graph/users \
  -H "Authorization: Bearer YOUR_OKTA_TOKEN" \
  -v
```

**Expected Response:**
```json
{
  "@odata.context": "https://graph.microsoft.com/v1.0/$metadata#users",
  "value": [
    {
      "id": "12345-67890-abcd-efgh",
      "displayName": "John Doe",
      "mail": "john@yourtenant.com",
      "userPrincipalName": "john@yourtenant.com",
      "jobTitle": "Developer"
    },
    ...
  ]
}
```

### Test 4: Check Mule Logs

You should see:

```
========================================
Calling Microsoft Graph API /users endpoint
Okta Token: eyJraWQiOiJmelh4akpiOTRCY21NWHdv...
Exchanging Okta token for Microsoft Graph API token using federated identity...
✓ Got Microsoft token: eyJ0eXAiOiJKV1QiLCJub25jZSI6...
Calling Graph API /users endpoint...
✓ Successfully retrieved users from Graph API
========================================
Graph API Response: {"@odata.context":"https://graph.microsoft.com/v1.0/$metadata#users","value":[...]}
```

---

## 🔍 How Token Exchange Works

### The Exchange Request:

```http
POST /3c7f3dbd-6321-4c10-bf89-feabfba9fc8e/oauth2/v2.0/token HTTP/1.1
Host: login.microsoftonline.com
Content-Type: application/x-www-form-urlencoded

grant_type=client_credentials
&client_id=708e0bdc-88e1-4c71-a14e-08f677fa09a4
&client_assertion_type=urn:ietf:params:oauth:client-assertion-type:jwt-bearer
&client_assertion=eyJraWQiOi... (YOUR OKTA TOKEN)
&scope=https://graph.microsoft.com/.default
```

### What Azure Does:

1. **Receives request** with Okta token as `client_assertion`
2. **Finds federated credential** matching:
   - Issuer: Okta authorization server
   - Subject: Okta client ID (from token)
   - Audience: `api://graph`
3. **Validates with Okta**: Calls Okta JWKS endpoint to verify signature
4. **Issues Microsoft token** if validation succeeds
5. **Returns token** with:
   - `iss`: Microsoft
   - `aud`: `https://graph.microsoft.com`
   - `tid`: Your tenant ID
   - `roles`: Graph API permissions

### The Microsoft Token:

```json
{
  "typ": "JWT",
  "alg": "RS256",
  "kid": "..."
}
{
  "aud": "https://graph.microsoft.com",
  "iss": "https://login.microsoftonline.com/3c7f3dbd-6321-4c10-bf89-feabfba9fc8e/v2.0",
  "iat": 1699363200,
  "exp": 1699367000,
  "tid": "3c7f3dbd-6321-4c10-bf89-feabfba9fc8e",
  "azp": "708e0bdc-88e1-4c71-a14e-08f677fa09a4",
  "roles": ["User.Read.All"]
}
```

**This token works with Graph API!** ✅

---

## 📊 Available Graph API Endpoints

You can add more endpoints by modifying your Mule flows:

### User Endpoints:

| Endpoint | Permission | Description |
|----------|------------|-------------|
| `/v1.0/users` | User.Read.All | List all users |
| `/v1.0/users/{id}` | User.Read.All | Get specific user |
| `/v1.0/me` | User.Read (delegated) | Current user (needs user context) |

### Group Endpoints:

| Endpoint | Permission | Description |
|----------|------------|-------------|
| `/v1.0/groups` | Group.Read.All | List all groups |
| `/v1.0/groups/{id}/members` | GroupMember.Read.All | Get group members |

### Device Endpoints:

| Endpoint | Permission | Description |
|----------|------------|-------------|
| `/v1.0/devices` | Device.Read.All | List all devices |
| `/v1.0/deviceManagement/managedDevices` | DeviceManagementManagedDevices.Read.All | Intune devices |

---

## 🛠️ Troubleshooting

### Error: 400 Bad Request (Token Exchange)

**Symptom:**
```
HTTP POST on resource 'https://login.microsoftonline.com:443/.../token' failed: bad request (400)
```

**Causes & Fixes:**

1. **Wrong grant type**:
   - ✅ Must use: `grant_type=client_credentials`
   - ❌ Not: `jwt-bearer` or `on_behalf_of`

2. **Missing client_assertion_type**:
   - ✅ Must include: `client_assertion_type=urn:ietf:params:oauth:client-assertion-type:jwt-bearer`

3. **Federated credential not configured**:
   - Go to Azure → App → Certificates & secrets → Federated credentials
   - Verify issuer, subject, audience match exactly

4. **Token expired**:
   - Get fresh Okta token (default 1 hour expiry)

### Error: 403 Forbidden (Graph API)

**Symptom:**
```
HTTP GET on resource 'https://graph.microsoft.com:443/v1.0/users' failed: forbidden (403)
```

**Causes & Fixes:**

1. **Missing Graph API permissions**:
   - ✅ Add `User.Read.All` in Azure → API permissions
   - ✅ **Grant admin consent** (critical!)

2. **Admin consent not granted**:
   - Azure → App → API permissions
   - Click "Grant admin consent for [Org]"
   - Verify green checkmarks

3. **Wrong permission type**:
   - ✅ Use **Application** permissions (for client credentials)
   - ❌ Not **Delegated** permissions (need user context)

### Error: 401 Unauthorized (Graph API)

**Symptom:**
```
HTTP GET on resource 'https://graph.microsoft.com:443/v1.0/users' failed: unauthorized (401)
```

**Causes & Fixes:**

1. **Token not exchanged**:
   - Check logs: Should see "Got Microsoft token"
   - If not, token exchange failed (see 400 errors above)

2. **Using Okta token directly**:
   - Okta tokens don't work with Graph API
   - Must exchange for Microsoft token first

3. **Token expired**:
   - Microsoft tokens expire (usually 1 hour)
   - Exchange fresh Okta token

### Error: Federated Credential Mismatch

**Symptom:** Token exchange fails silently or with generic error

**Fix:** Verify exact match:

**In Azure federated credential:**
```
Issuer: https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697
Subject: 0oax3zs7uwi2GRHZx697
Audience: api://graph
```

**In Okta token (decode at jwt.io):**
```json
{
  "iss": "https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697",  ← Must match Issuer
  "sub": "0oax3zs7uwi2GRHZx697",  ← Must match Subject
  "aud": "api://graph"  ← Must match Audience
}
```

**All three must match exactly!** (case-sensitive, no trailing slashes)

---

## 🚀 Deployment Checklist

### Before Deploying:

- [ ] Azure app registration created
- [ ] Azure client secret saved securely
- [ ] Federated credential configured with Okta details
- [ ] Graph API permissions added
- [ ] Admin consent granted (green checkmarks)
- [ ] config.yaml updated with all credentials
- [ ] Tested locally successfully
- [ ] Autodiscovery commented out (for local) or configured (for CloudHub)

### Deploy to CloudHub:

```bash
# Build
mvn clean package

# Deploy via Runtime Manager
# Upload: target/simple-starter-app-1.0.0-mule-application.jar
# Add property: microsoft.clientSecret = YOUR_SECRET
```

### Verify Deployment:

```bash
# Test health
curl https://your-app.cloudhub.io/api/health

# Test Graph API
curl https://your-app.cloudhub.io/api/graph/users \
  -H "Authorization: Bearer YOUR_OKTA_TOKEN"
```

---

## 📈 Monitoring & Logs

### Key Log Messages:

**Success:**
```
✓ Got Microsoft token: eyJ0eXAiOiJKV1QiLCJub25jZSI6...
✓ Successfully retrieved users from Graph API
```

**Token Exchange:**
```
Exchanging Okta token for Microsoft Graph API token using federated identity...
```

**Errors:**
```
ERROR: HTTP POST on resource '.../token' failed: bad request (400)
ERROR: HTTP GET on resource '.../users' failed: forbidden (403)
```

### Enable Verbose Logging:

Add to runtime properties:
```
-Dmule.verbose.exceptions=true
```

---

## 🎓 Learn More

- [Microsoft Graph API Documentation](https://docs.microsoft.com/graph)
- [Workload Identity Federation](https://docs.microsoft.com/azure/active-directory/develop/workload-identity-federation)
- [Okta OAuth 2.0](https://developer.okta.com/docs/guides/implement-oauth-for-okta/main/)
- [MuleSoft HTTP Connector](https://docs.mulesoft.com/http-connector/latest/)

---

## ✅ Success Criteria

Your integration is working correctly when:

1. ✅ Can get Okta token successfully
2. ✅ Token exchange returns Microsoft token
3. ✅ Graph API returns user data (not 401/403)
4. ✅ Logs show complete flow without errors
5. ✅ Response contains actual user data from your tenant

**Congratulations! Your Okta-Azure-Graph integration is complete!** 🎉

---

**Last Updated:** 2025-11-10
**Tested With:** Mule 4.9.0, Azure Entra ID, Okta

