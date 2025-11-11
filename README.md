# Federated Identity Sample

This project demonstrates federated identity patterns for protecting multiple APIs using a single Okta instance.

## 📚 Overview

This sample shows how to implement **API-led connectivity** with **federated OAuth 2.0 authentication** across multiple API layers:

- **PAPI (Process API)**: Team-specific process APIs
- **SAPI (System API)**: Shared system APIs
- **Single Okta Instance**: Centralized identity provider

## 🏗️ Architecture Patterns

This project demonstrates three federated identity patterns:

### Pattern 1: Token Forwarding + Scope Validation
- External token validated at PAPI layer
- Same token forwarded to SAPI
- Both layers validate scopes and claims
- **Best for**: External APIs with user context

### Pattern 2: Client Credentials (Service-to-Service)
- External token validated at PAPI
- PAPI gets service token for SAPI calls
- SAPI validates service token
- **Best for**: Internal microservices

### Pattern 3: Token Exchange (OAuth 2.0 RFC 8693)
- User token exchanged for service token
- Preserves user context in `act` claim
- Service identity in `sub` claim
- **Best for**: Enterprise scenarios with Okta Identity Engine

## 🚀 Quick Start

### Prerequisites
- Anypoint Studio 7.x or higher
- Mule Runtime 4.9.0 or higher
- Java 17+
- Okta account (free developer account)

### 1. Configure Okta

1. Create an Okta developer account at https://developer.okta.com/signup/
2. Create an OAuth Authorization Server
3. Create scopes for your APIs:
   ```
   - papi.team1.read
   - papi.team1.write
   - sapi.customers.read
   - sapi.orders.read
   ```
4. Create OAuth applications for each PAPI service

### 2. Update Configuration

Edit `src/main/resources/config.yaml`:

```yaml
http:
  host: "0.0.0.0"
  port: "8081"

okta:
  domain: "your-domain.okta.com"
  issuer: "https://your-domain.okta.com/oauth2/default"
  audience: "api://mycompany"
  
  # For service-to-service (PAPI → SAPI)
  clientId: "your-papi-client-id"
  clientSecret: "your-papi-client-secret"
  tokenUrl: "https://your-domain.okta.com/oauth2/default/v1/token"

sapi:
  endpoint: "https://your-sapi.cloudhub.io"
  requiredScopes: "sapi.customers.read"
```

### 3. Run the Application

**In Anypoint Studio:**
- Right-click project → Run As → Mule Application

**Via Maven:**
```bash
mvn clean package
mvn mule:run
```

## 📋 API Endpoints

| Endpoint | Method | Auth Required | Description |
|----------|--------|---------------|-------------|
| `/api/health` | GET | ❌ No | Health check endpoint |
| `/api/papi/customers` | GET | ✅ Yes | PAPI endpoint (pattern 1: token forwarding) |
| `/api/papi/orders` | GET | ✅ Yes | PAPI endpoint (pattern 2: client credentials) |
| `/api/sapi/customers` | GET | ✅ Yes | SAPI endpoint (validates forwarded token) |
| `/api/sapi/orders` | GET | ✅ Yes | SAPI endpoint (validates service token) |

## 🧪 Testing

### Get OAuth Token

```bash
curl -X POST \
  'https://your-domain.okta.com/oauth2/default/v1/token' \
  -H 'Content-Type: application/x-www-form-urlencoded' \
  -u 'CLIENT_ID:CLIENT_SECRET' \
  -d 'grant_type=client_credentials&scope=papi.team1.read sapi.customers.read'
```

### Test PAPI Endpoint (Pattern 1: Token Forwarding)

```bash
curl http://localhost:8081/api/papi/customers \
  -H 'Authorization: Bearer YOUR_TOKEN'
```

### Test PAPI Endpoint (Pattern 2: Client Credentials)

```bash
curl http://localhost:8081/api/papi/orders \
  -H 'Authorization: Bearer YOUR_TOKEN'
```

## 🔐 Security Model

### Scope Matrix

| Client Type | PAPI Scope | SAPI Scope | Access Level |
|-------------|------------|------------|--------------|
| Team 1 Mobile App | `papi.team1.read` | `sapi.customers.read` | Read customers |
| Team 1 Admin | `papi.team1.write` | `sapi.customers.write` | Full customers access |
| Team 2 Service | `papi.team2.read` | `sapi.orders.read` | Read orders only |

### Token Validation

**PAPI Layer:**
- Validates issuer, audience, signature
- Checks PAPI-specific scopes
- Validates token expiration

**SAPI Layer:**
- Validates issuer, audience, signature
- Checks SAPI-specific scopes
- Identifies calling service (for pattern 2)

## 📊 Flow Diagrams

### Pattern 1: Token Forwarding
```
Client → [Token A] → PAPI (validates PAPI scope)
                       ↓
                     [Token A] → SAPI (validates SAPI scope)
```

### Pattern 2: Client Credentials
```
Client → [Token A] → PAPI (validates PAPI scope)
                       ↓
                     Okta (get Token B)
                       ↓
                     [Token B] → SAPI (validates SAPI scope)
```

## 🛠️ Configuration Options

### API Manager Policies

Both PAPI and SAPI should have API Manager policies configured:

**PAPI Policy:**
```yaml
OAuth 2.0 Token Validation:
  JWKS URL: https://your-domain.okta.com/oauth2/default/v1/keys
  Issuer: https://your-domain.okta.com/oauth2/default
  Audience: api://mycompany
  Scopes: papi.team1.read
```

**SAPI Policy:**
```yaml
OAuth 2.0 Token Validation:
  JWKS URL: https://your-domain.okta.com/oauth2/default/v1/keys
  Issuer: https://your-domain.okta.com/oauth2/default
  Audience: api://mycompany
  Scopes: sapi.customers.read OR sapi.orders.read
```

## 📖 Documentation

This project is based on the original simple-mule-starter project and includes:

- OAuth JWT token validation
- Multiple authentication patterns
- Federated identity across API layers
- API Manager policy integration
- Microsoft Graph API integration examples

For detailed setup guides, see:
- `OAUTH_SETUP_GUIDE.md` - Okta configuration
- `API_MANAGER_SETUP_GUIDE.md` - API Manager setup
- `GRAPH_API_INTEGRATION.md` - Microsoft Graph integration

## 🤝 Multi-Team Collaboration

This sample demonstrates how multiple teams can:
- Build their own PAPI layers
- Share common SAPI layers
- Use the same Okta instance
- Have fine-grained access control
- Maintain security boundaries

## 📝 Notes

- This is a demonstration project showing federated identity patterns
- For production use, implement proper error handling
- Use secure properties for credentials
- Enable request/response logging for debugging
- Consider token caching to reduce latency

## 🆘 Troubleshooting

### Common Issues

**401 Unauthorized:**
- Check token is not expired
- Verify scopes in token match required scopes
- Ensure Authorization header format: `Bearer <token>`

**403 Forbidden:**
- Token valid but missing required scope
- Check Okta app configuration for allowed scopes

**Token request fails:**
- Verify client ID and secret
- Check Okta domain and authorization server ID
- Ensure grant type is enabled for the OAuth app

## 📚 Related Projects

- `simple-mule-starter` - Original OAuth starter project
- `mule-intune-app` - Microsoft Intune integration

## 📄 License

This is a sample project for educational purposes.

---

**Built with MuleSoft** 🚀
# federated-id-sample
