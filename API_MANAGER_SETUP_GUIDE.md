# API Manager & Exchange Setup - OAuth JWT Policy Enforcement

This guide shows you how to use **API Manager** to enforce OAuth JWT validation instead of handling it in your Mule code. The API Gateway will validate tokens automatically.

---

## Overview: Two Approaches to OAuth Protection

### ❌ Current Approach (Code-based validation)
- JWT validation logic in your Mule flows
- You manually decode and validate tokens
- More code to maintain

### ✅ API Manager Approach (Policy-based validation)
- API Gateway enforces OAuth policy
- No validation code needed in your Mule app
- Centralized policy management
- **This is the recommended approach!**

---

## Part 1: Prepare Your Mule Application

### Step 1: Simplify Your Mule Flow (Remove JWT Validation Code)

Since API Manager will handle JWT validation, you can **remove** the validation logic from your Mule flow.

**Your flow should look like this:**

```xml
<flow name="protected-api-flow">
    <http:listener config-ref="HTTP_Listener_Config" path="/api/protected"/>
    
    <!-- No JWT validation needed - API Manager handles it! -->
    <!-- Token details will be available in attributes.headers -->
    
    <ee:transform>
        <ee:message>
            <ee:set-payload><![CDATA[%dw 2.0
output application/json
---
{
    status: "Success",
    message: "Request processed successfully",
    timestamp: now()
}]]></ee:set-payload>
        </ee:message>
    </ee:transform>
    
    <logger level="INFO" message="Request completed successfully"/>
</flow>
```

**Benefits:**
- ✅ Simpler code
- ✅ No JWT validation logic needed
- ✅ API Gateway injects validated token info into request headers
- ✅ Centralized policy management

---

## Part 2: Deploy to CloudHub (Runtime Manager)

### Step 2: Verify Your Deployment

Since you've already deployed to Runtime Manager:

1. **Login to Anypoint Platform**: https://anypoint.mulesoft.com
2. **Go to Runtime Manager**
3. **Verify your application is deployed**:
   - Status should be: ✅ **Started**
   - Note the **CloudHub URL**: `https://your-app-name.cloudhub.io`
   - Or **Runtime Fabric URL** if using RTF

4. **Test health endpoint**:
   ```bash
   curl https://your-app-name.cloudhub.io/api/health
   ```

---

## Part 3: Publish API to Exchange

### Step 3: Option A - Publish Using Studio (Easiest)

1. **In Anypoint Studio**:
   - Right-click on your project
   - Select **Anypoint Platform** → **Publish to Exchange**

2. **Fill in the details**:
   - **Asset Name**: `simple-mule-starter` (auto-filled)
   - **Asset Version**: `1.0.0`
   - **API Version**: `v1`
   - **Asset Type**: Leave as **Application** or choose **REST API**
   - **Description**: Add a description
   - Click **Next**

3. **Review and Publish**:
   - Review the details
   - Click **Finish**
   - Wait for upload to complete

### Step 3: Option B - Publish Using Exchange UI

1. **Build your application JAR**:
   ```bash
   cd /Users/ahooda/simple-mule-starter
   mvn clean package
   ```
   Creates: `target/simple-mule-starter-1.0.0-mule-application.jar`

2. **Go to Anypoint Exchange**:
   - Login to https://anypoint.mulesoft.com/exchange/
   - Click **Publish new asset**

3. **Select Asset Type**:
   - Choose **REST API**
   - Click **Next**

4. **Upload Asset**:
   - **Name**: `Simple Mule Starter API`
   - **Asset ID**: `simple-mule-starter-api`
   - **Version**: `1.0.0`
   - **Lifecycle State**: `Stable`
   - **Upload Implementation**: Upload your JAR file
   - Click **Publish**

### Step 3: Option C - Create API Specification (Recommended for Full Features)

If you want full API documentation and proper endpoint visibility:

1. **I'll create a RAML specification for your API** (see next section)
2. **Publish the RAML to Exchange** first
3. **Then link your deployed Mule app to this API specification**

---

## Part 4: Create API Instance in API Manager

### Step 4: Navigate to API Manager

1. **In Anypoint Platform**:
   - Click **API Manager** in the left navigation
   - Select your **Environment** (e.g., Sandbox, Production)

### Step 5: Create API Instance from Exchange

1. **Click "Manage API"** → **Manage API from Exchange**

2. **Select your API**:
   - Search for: `simple-mule-starter` or your asset name
   - Select your API from the list
   - Click **Next**

3. **Configure API Details**:
   - **API Name**: `Simple Mule Starter API`
   - **Asset Version**: `1.0.0`
   - **API Version**: `v1`
   - **Managing Type**: ✅ **Endpoint with Proxy**
     - Or **Basic Endpoint** if you want API Manager to just manage without proxy

4. **Configure Implementation**:
   - **Select existing proxy or endpoint**: Choose this option
   - **Type**: `HTTP API`
   - **Implementation URI**: Your CloudHub URL
     - Example: `https://your-app-name.cloudhub.io`
   - **Path**: Leave empty or `/`
   - **Port**: `443` (for HTTPS CloudHub URLs)

5. **Configure Proxy Endpoint** (if using proxy):
   - **Scheme**: `HTTPS`
   - **Port**: `443`
   - **Path**: `/api` (or leave as `/`)
   - **Proxy Version**: Use latest
   - Click **Save**

### Step 6: Alternative - Manage API Without Proxy (Simpler)

If you don't want a proxy layer:

1. **In Step 3 above**, choose:
   - **Managing Type**: ✅ **Basic Endpoint**

2. **Configure Endpoint**:
   - **Implementation URI**: `https://your-app-name.cloudhub.io`
   - **Consumer Endpoint**: `https://your-app-name.cloudhub.io`
   - **Path**: `/`
   - Click **Save**

3. **This approach**:
   - ✅ No proxy layer (simpler)
   - ✅ Policies apply directly to your CloudHub app
   - ✅ No additional deployment needed
   - ⚠️ May have limitations on some policies

---

## Part 5: Apply OAuth 2.0 JWT Policy

### Step 7: Add JWT Validation Policy

1. **In API Manager**, click on your API instance

2. **Go to Policies** tab

3. **Click "Apply New Policy"**

4. **Search for OAuth policy**:
   - Find: **OAuth 2.0 Token Validation** or **OpenID Connect OAuth 2.0 Token Enforcement**
   - Select the policy
   - Click **Configure Policy**

### Step 8: Configure JWT Validation Policy

#### For OAuth 2.0 Token Validation Policy:

**Configuration:**

1. **Scopes**: Leave empty or add specific scopes
   - Example: `read write`

2. **Scope Validation Criteria**:
   - ✅ Contains all scopes
   - Or: Contains any scope

3. **Token Validation Endpoint**:
   - Use Okta's introspection endpoint
   - URL: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/introspect`
   - **Client ID**: Your Okta Client ID
   - **Client Secret**: Your Okta Client Secret

4. **Advanced Settings**:
   - **Expose Headers**: ✅ Enable (to pass token info to your app)
   - **Skip Client ID Validation**: Based on your needs

5. **Click "Apply"**

#### For OpenID Connect Policy (JWT Validation):

**Configuration:**

1. **JWT Origin**:
   - ✅ HTTP Bearer Authentication Header

2. **Token Validation Method**:
   - ✅ **JWT Validation using JWKS**

3. **JWKS URL**:
   ```
   https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/keys
   ```

4. **JWT Claims Validations** (click "Add validation"):
   - **Claim**: `iss` (Issuer)
     - **Value**: `https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697`
     - **Validation**: Equals
   
   - **Claim**: `aud` (Audience)
     - **Value**: `api://graph` (your configured audience)
     - **Validation**: Equals

5. **Scope Validations** (optional):
   - Add required scopes if needed
   - Example: `read`, `write`

6. **Expose Headers**: ✅ Enable
   - This makes token claims available as headers to your app

7. **Click "Apply"**

---

## Part 6: Test Your Protected API

### Step 9: Test Without Token (Should Fail)

```bash
curl -X GET https://your-app-name.cloudhub.io/api/protected
```

**Expected Response** (401 Unauthorized):
```json
{
  "error": "Unauthorized",
  "message": "Invalid or missing authentication token"
}
```

✅ **This means the policy is working!**

### Step 10: Get OAuth Token from Okta

```bash
curl -X POST \
  'https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/token' \
  -H 'Content-Type: application/x-www-form-urlencoded' \
  -u 'YOUR_CLIENT_ID:YOUR_CLIENT_SECRET' \
  -d 'grant_type=client_credentials&scope=read write'
```

**Copy the `access_token` from the response**

### Step 11: Test With Valid Token (Should Succeed)

```bash
curl -X GET https://your-app-name.cloudhub.io/api/protected \
  -H 'Authorization: Bearer YOUR_ACCESS_TOKEN_HERE'
```

**Expected Response** (200 OK):
```json
{
  "status": "Success",
  "message": "Request processed successfully",
  "timestamp": "2025-11-07T..."
}
```

✅ **Success! Your API is now protected by API Manager!**

---

## Part 7: Access Token Claims in Your Mule App

### Step 12: Use Token Information in Your Flow

When **Expose Headers** is enabled, API Manager injects token claims as headers:

**Available Headers:**
- `X-AGW-client_id` - OAuth Client ID
- `X-AGW-client_name` - OAuth Client Name
- `X-AGW-scope` - Token scopes
- Custom claims from your JWT

**Access in DataWeave:**

```xml
<ee:transform>
    <ee:message>
        <ee:set-payload><![CDATA[%dw 2.0
output application/json
---
{
    status: "Success",
    clientId: attributes.headers."x-agw-client_id",
    scopes: attributes.headers."x-agw-scope",
    user: attributes.headers."x-agw-sub" // Subject claim
}]]></ee:set-payload>
    </ee:message>
</ee:transform>
```

---

## Part 8: Additional Configurations

### Step 13: Add Rate Limiting (Optional)

1. In **API Manager** → **Policies**
2. Click **Apply New Policy**
3. Search for: **Rate Limiting**
4. Configure:
   - **Number of Requests**: `100`
   - **Time Period**: `1 minute`
   - Click **Apply**

### Step 14: Add IP Whitelist (Optional)

1. In **API Manager** → **Policies**
2. Click **Apply New Policy**
3. Search for: **IP Whitelist** or **IP Blacklist**
4. Configure allowed/blocked IP ranges
5. Click **Apply**

### Step 15: View Analytics

1. In **API Manager**, click on your API
2. Go to **Analytics** tab
3. View:
   - Request counts
   - Response times
   - Error rates
   - Policy violations

---

## Policy Order Matters!

Policies are executed in order. Recommended order:

1. **IP Whitelist** (if used)
2. **Rate Limiting** (if used)
3. **OAuth 2.0 JWT Validation** ← Most important
4. **CORS** (if needed)
5. **Header Injection** (if needed)

**To reorder**: Drag and drop policies in API Manager

---

## Summary: What You Achieved

✅ **Deployed Mule app to Runtime Manager**
✅ **Published API to Exchange**
✅ **Created API instance in API Manager**
✅ **Applied OAuth JWT validation policy**
✅ **Centralized security management**
✅ **No validation code in your Mule app**

---

## Clean Up Your Mule Code

Since API Manager handles JWT validation, you can **remove**:

1. All JWT validation flows (`validate-jwt-token-flow`, etc.)
2. JWT decoding logic
3. Authorization header extraction
4. Token validation error handlers (API Manager handles this)

**Keep only:**
- Business logic
- Data transformations
- Integration flows
- Health check endpoint

---

## Troubleshooting

### Issue: Policy Not Enforcing

**Check:**
- ✅ Policy status is "Applied" (not "Applying")
- ✅ API instance is in "Active" state
- ✅ CloudHub app is using correct environment properties
- ✅ Autodiscovery is configured (if using proxy)

### Issue: "Policy not found" or 404

**Check:**
- ✅ Correct Implementation URI in API Manager
- ✅ Path mapping is correct
- ✅ CloudHub app is actually deployed and running

### Issue: Token Valid but Still Getting 401

**Check:**
- ✅ JWKS URL is correct
- ✅ Issuer claim validation matches your Okta issuer exactly
- ✅ Audience claim matches what's in your token
- ✅ Token hasn't expired
- ✅ Authorization header format: `Bearer <token>`

---

## Next Steps

1. **Want me to clean up your Mule code** by removing the JWT validation logic?
2. **Want me to create a RAML specification** for better API documentation in Exchange?
3. **Need help with Autodiscovery configuration** for proxy deployment?

Let me know what you'd like to do next!

