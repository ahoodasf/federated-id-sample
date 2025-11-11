# OAuth JWT Protection Setup - Complete Guide

## 📚 Documentation Overview

This project includes comprehensive guides for protecting your Mule API with OAuth JWT tokens using **API Manager** and integrating with **Microsoft Graph API** using Workload Identity Federation.

---

## 🎯 Recommended Approach: API Manager Policy

Instead of validating JWT tokens in your Mule code, use **API Manager** to enforce OAuth policies at the Gateway level.

### Why API Manager?
- ✅ No validation code in your Mule app
- ✅ Centralized security management
- ✅ Easy to update policies without redeploying
- ✅ Built-in analytics and monitoring
- ✅ Supports multiple policies (rate limiting, IP whitelist, etc.)

---

## 📖 Available Guides

### 🚀 **START HERE**: Quick Exchange + API Manager Steps
**File**: `QUICK_EXCHANGE_API_MANAGER_STEPS.md`

**What it covers:**
- Step-by-step UI instructions
- Publishing to Exchange
- Creating API instance in API Manager
- Applying OAuth JWT policy
- Testing your protected API

**Time to complete**: 15-20 minutes

---

### 📘 **Detailed Setup**: API Manager Complete Guide
**File**: `API_MANAGER_SETUP_GUIDE.md`

**What it covers:**
- Complete explanation of API Manager approach
- Detailed policy configuration options
- How to access token claims in your app
- Advanced configurations (rate limiting, IP whitelist)
- Troubleshooting guide
- Analytics and monitoring

**Use this for**: Deep understanding and advanced configurations

---

### 🔐 **OAuth Provider Setup**: Okta Configuration
**File**: `OAUTH_SETUP_GUIDE.md`

**What it covers:**
- Creating Okta developer account
- Setting up OAuth applications
- Configuring authorization servers
- Creating scopes
- Getting test tokens
- Postman configuration

**Use this if**: You need to set up Okta from scratch

---

### ⚡ **Quick Testing**: Test Guide
**File**: `QUICK_TEST_GUIDE.md`

**What it covers:**
- Your specific Okta configuration
- Copy-paste cURL commands
- Postman collection setup
- Testing checklist

**Use this for**: Quick API testing with your existing Okta setup

---

### 🔗 **Graph API Integration**: Microsoft Graph API Guide
**File**: `GRAPH_API_INTEGRATION.md`

**What it covers:**
- Workload Identity Federation setup
- Okta-Azure federated credentials
- Token exchange flow
- Microsoft Graph API integration
- Troubleshooting Graph API errors
- Complete step-by-step setup

**Use this for**: Integrating Microsoft Graph API with Okta federation

---

## 🗂️ Project Structure

```
simple-mule-starter/
├── src/
│   └── main/
│       ├── mule/
│       │   └── simple-api.xml              # Your Mule flows
│       └── resources/
│           ├── api/
│           │   └── simple-api.raml         # API specification ✨ NEW
│           ├── config.yaml                 # Configuration
│           ├── log4j2.xml                  # Logging config
│           └── mule-artifact.json          # Artifact metadata
├── exchange-docs/
│   └── home.md                             # Exchange documentation
├── pom.xml                                 # Maven configuration
├── README.md                               # General project README
├── README_OAUTH_JWT.md                     # This file
├── QUICK_EXCHANGE_API_MANAGER_STEPS.md    # Quick setup guide 🚀
├── API_MANAGER_SETUP_GUIDE.md             # Detailed API Manager guide
├── OAUTH_SETUP_GUIDE.md                   # Okta setup guide
└── QUICK_TEST_GUIDE.md                    # Testing guide
```

---

## 🎬 Getting Started - 3 Simple Steps

### Step 1: Publish to Exchange
Follow: `QUICK_EXCHANGE_API_MANAGER_STEPS.md` → **STEP 1**

- Use Anypoint Studio: Right-click → Publish to Exchange
- Or use Exchange UI with the RAML file or JAR

### Step 2: Create API Instance in API Manager
Follow: `QUICK_EXCHANGE_API_MANAGER_STEPS.md` → **STEP 2**

- Navigate to API Manager
- Manage API from Exchange
- Configure endpoint with your CloudHub URL

### Step 3: Apply OAuth JWT Policy
Follow: `QUICK_EXCHANGE_API_MANAGER_STEPS.md` → **STEP 3**

- Apply OpenID Connect OAuth 2.0 policy
- Configure with your Okta JWKS URL
- Add claim validations for issuer and audience

**That's it!** Your API is now protected by OAuth JWT at the Gateway level.

---

## 🔧 Your Current Configuration

**From `config.yaml`:**
```yaml
okta:
  domain: "trial-1599626.okta.com"
  issuer: "https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697"
  jwksUri: "https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/keys"
  audience: "api://graph"
```

**Use these values when configuring API Manager policy:**
- JWKS URL: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/keys`
- Issuer claim: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697`
- Audience claim: `api://graph`

---

## 📋 API Endpoints

| Endpoint | Method | Auth Required | Description |
|----------|--------|---------------|-------------|
| `/api/health` | GET | ❌ No | Health check endpoint |
| `/api/protected` | GET/POST | ✅ Yes | Decode & log JWT token, returns "Success" |
| `/api/graph/users` | GET | ✅ Yes | **List users from Microsoft Graph API** 🆕 |
| `/api/graph/me` | GET | ✅ Yes | Get current user profile (requires delegated permissions) 🆕 |

---

## 🔑 Getting OAuth Tokens

### Using cURL:
```bash
curl -X POST \
  'https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/token' \
  -H 'Content-Type: application/x-www-form-urlencoded' \
  -u 'YOUR_CLIENT_ID:YOUR_CLIENT_SECRET' \
  -d 'grant_type=client_credentials&scope=read write'
```

### Using Postman:
See: `QUICK_TEST_GUIDE.md` → **Postman Collection Setup**

---

## 🧪 Testing Your Protected API

### Without Token (Should Fail):
```bash
curl https://your-app.cloudhub.io/api/protected
```
**Expected**: 401 Unauthorized

### With Token (Should Succeed):
```bash
curl https://your-app.cloudhub.io/api/protected \
  -H 'Authorization: Bearer YOUR_TOKEN_HERE'
```
**Expected**: 200 OK with JSON response

---

## 🎨 Architecture Flow

```
┌─────────────┐
│   Client    │
└──────┬──────┘
       │ GET /api/protected
       │ Authorization: Bearer <JWT>
       ↓
┌──────────────────────────┐
│   API Manager Gateway    │ ← Validates JWT token
│   - Check signature      │   using Okta JWKS
│   - Verify claims        │
│   - Check expiration     │
└──────┬───────────────────┘
       │ (if valid)
       │ Injects headers with token info
       ↓
┌──────────────────────────┐
│   Your Mule App          │
│   (CloudHub/RTF)         │ ← No validation needed!
│   - Process request      │   Just handle business logic
│   - Return response      │
└──────┬───────────────────┘
       │
       ↓
┌─────────────┐
│   Response  │
└─────────────┘
```

---

## 📊 Features Enabled by API Manager

Once you set up API Manager, you get:

✅ **Security**
- OAuth JWT validation
- Rate limiting
- IP whitelist/blacklist
- CORS policies

✅ **Monitoring**
- Request analytics
- Response times
- Error rates
- Policy violations

✅ **Management**
- SLA tiers
- Client applications
- API contracts
- Version management

---

## 🚨 Important Notes

### Current Implementation
Your Mule app currently has JWT validation code built-in. This is useful for:
- ✅ Local development/testing
- ✅ Understanding JWT structure
- ✅ Learning purposes

### For Production
When using API Manager:
- ⚠️ The validation code in your Mule app becomes **redundant**
- ✅ API Manager handles all validation at the Gateway
- ✅ You can simplify your Mule flows
- ✅ Consider removing the validation logic for cleaner code

**Want me to clean up your Mule flows?** Let me know!

---

## 🔄 Code Simplification (Optional)

After API Manager is configured, you can simplify your flows:

**Before** (current):
```xml
<flow name="protected-api-flow">
    <http:listener .../>
    <!-- JWT validation logic here -->
    <flow-ref name="validate-jwt-token-flow"/>
    <flow-ref name="decode-jwt-token-flow"/>
    <flow-ref name="log-token-details-flow"/>
    <!-- Business logic -->
</flow>
```

**After** (with API Manager):
```xml
<flow name="protected-api-flow">
    <http:listener .../>
    <!-- API Manager already validated! -->
    <!-- Token info available in headers -->
    <!-- Just business logic -->
    <ee:transform>...</ee:transform>
</flow>
```

---

## 🆘 Need Help?

### For Setup Questions:
- Exchange publishing: `QUICK_EXCHANGE_API_MANAGER_STEPS.md` → Step 1
- API Manager config: `QUICK_EXCHANGE_API_MANAGER_STEPS.md` → Step 2-3
- Policy details: `API_MANAGER_SETUP_GUIDE.md`

### For Okta Questions:
- Account setup: `OAUTH_SETUP_GUIDE.md` → Part 1
- App configuration: `OAUTH_SETUP_GUIDE.md` → Step 2-4
- Getting tokens: `QUICK_TEST_GUIDE.md`

### For Testing Questions:
- Quick tests: `QUICK_TEST_GUIDE.md`
- Postman setup: `QUICK_TEST_GUIDE.md` → Postman Collection Setup
- Troubleshooting: `API_MANAGER_SETUP_GUIDE.md` → Troubleshooting

---

## ✨ Next Steps

1. ✅ **Follow the Quick Setup**: `QUICK_EXCHANGE_API_MANAGER_STEPS.md`
2. ✅ **Test your protected API** with OAuth tokens
3. ✅ **View analytics** in API Manager
4. ✅ **Add additional policies** (rate limiting, etc.)
5. ✅ **Clean up Mule code** (optional - remove validation logic)

---

## 📞 Support

For issues or questions:
1. Check the troubleshooting sections in each guide
2. Review Anypoint Platform documentation
3. Check API Manager status page
4. Contact your MuleSoft admin/architect

---

**You're all set!** 🎉

Start with `QUICK_EXCHANGE_API_MANAGER_STEPS.md` and you'll have your API protected with OAuth JWT in about 15 minutes.

