#!/bin/bash

# Minimal reproduction script for @tim-smart/openapi-gen issue with "items": false

echo "=== @tim-smart/openapi-gen Bug Reproduction ==="
echo "Issue: Generator fails on valid OpenAPI 3.1 specs with 'items: false'"
echo ""

# Test 1: Original spec with "items": false (should fail)
echo "Test 1: Running generator on spec with 'items: false'..."
echo "Command: npx @tim-smart/openapi-gen -s minimal-repro.json -n TestClient"
echo ""
npx @tim-smart/openapi-gen -s minimal-repro.json -n TestClient > output-error.ts 2>&1
EXIT_CODE=$?

if [ $EXIT_CODE -ne 0 ]; then
    echo "❌ FAILED (as expected) with exit code $EXIT_CODE"
    echo "Error output:"
    cat output-error.ts | grep -A2 "ERROR"
else
    echo "✅ Unexpectedly succeeded"
fi

echo ""
echo "---"
echo ""

# Test 2: Workaround spec with "items": {} (should work)
echo "Test 2: Running generator on spec with 'items: {}' workaround..."
echo "Command: npx @tim-smart/openapi-gen -s minimal-repro-workaround.json -n TestClient"
echo ""
npx @tim-smart/openapi-gen -s minimal-repro-workaround.json -n TestClient > output-workaround.ts 2>&1
EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo "✅ SUCCESS (workaround works)"
    echo "Generated $(wc -l < output-workaround.ts) lines of TypeScript code"
else
    echo "❌ Failed with exit code $EXIT_CODE"
    cat output-workaround.ts | grep -A2 "ERROR"
fi

echo ""
echo "=== Summary ==="
echo "The generator fails on valid OpenAPI 3.1 specs that use JSON Schema boolean form."
echo "'items: false' means no additional items beyond prefixItems are allowed."
echo "This is valid in OpenAPI 3.1 but causes: TypeError: Cannot use 'in' operator to search for 'type' in false"