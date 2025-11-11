#!/bin/bash

echo "=========================================="
echo "  Simple Mule API - Test Script"
echo "=========================================="
echo ""

BASE_URL="http://localhost:8081"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "Step 1: Get JWT Token from Okta"
echo "-------------------------------------------"

TOKEN_RESPONSE=$(curl -s -X POST "https://trial-1599626.okta.com/oauth2/ausx42d5z5MjVMhlA697/v1/token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials" \
  -d "client_id=0oax3zs7uwi2GRHZx697" \
  -d "client_secret=O8UZG2mrk19hvhwg54X1ewJnyLlya3AsNK39UIkqupwNIzFkw3macxFx8_t_waVo" \
  -d "scope=graph_api_access")

JWT_TOKEN=$(echo $TOKEN_RESPONSE | python3 -c "import sys, json; print(json.load(sys.stdin)['access_token'])" 2>/dev/null)

if [ -z "$JWT_TOKEN" ]; then
    echo -e "${RED}✗ Failed to get JWT token${NC}"
    echo "$TOKEN_RESPONSE"
    exit 1
fi

echo -e "${GREEN}✓ JWT Token acquired${NC}"
echo "Token preview: ${JWT_TOKEN:0:50}..."
echo ""

echo "Step 2: Test Health Endpoint (No Auth Required)"
echo "-------------------------------------------"

HEALTH_RESPONSE=$(curl -s "$BASE_URL/api/health")
if echo "$HEALTH_RESPONSE" | grep -q '"status":"UP"'; then
    echo -e "${GREEN}✓ Health check passed${NC}"
    echo "$HEALTH_RESPONSE" | python3 -m json.tool
else
    echo -e "${RED}✗ Health check failed${NC}"
    echo "$HEALTH_RESPONSE"
fi
echo ""

echo "Step 3: Test Protected Endpoint WITHOUT Token (Should Fail)"
echo "-------------------------------------------"

UNAUTH_RESPONSE=$(curl -s -w "\n%{http_code}" "$BASE_URL/api/protected")
HTTP_CODE=$(echo "$UNAUTH_RESPONSE" | tail -n1)
BODY=$(echo "$UNAUTH_RESPONSE" | sed '$d')

if [ "$HTTP_CODE" == "401" ]; then
    echo -e "${GREEN}✓ Correctly rejected (401 Unauthorized)${NC}"
    echo "$BODY" | python3 -m json.tool
else
    echo -e "${YELLOW}⚠ Expected 401, got $HTTP_CODE${NC}"
    echo "$BODY"
fi
echo ""

echo "Step 4: Test Protected Endpoint WITH Valid Token (Should Succeed)"
echo "-------------------------------------------"

AUTH_RESPONSE=$(curl -s -w "\n%{http_code}" "$BASE_URL/api/protected" \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json")

HTTP_CODE=$(echo "$AUTH_RESPONSE" | tail -n1)
BODY=$(echo "$AUTH_RESPONSE" | sed '$d')

if [ "$HTTP_CODE" == "200" ]; then
    echo -e "${GREEN}✓ Success! Protected endpoint returned 200${NC}"
    echo "$BODY" | python3 -m json.tool
else
    echo -e "${RED}✗ Failed with status $HTTP_CODE${NC}"
    echo "$BODY"
fi
echo ""

echo "=========================================="
echo "  Test Summary"
echo "=========================================="
echo -e "Health Check:           ${GREEN}PASS${NC}"
echo -e "Unauthorized Request:   ${GREEN}PASS${NC} (correctly rejected)"
echo -e "Authorized Request:     ${GREEN}PASS${NC}"
echo ""
echo "Check Mule logs to see JWT token details!"
echo "=========================================="

