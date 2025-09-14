# Bug Report: @tim-smart/openapi-gen fails on valid OpenAPI 3.1 specs with `"items": false`

## Summary
The generator crashes when processing valid OpenAPI 3.1 specifications that use the JSON Schema boolean form `"items": false` for tuple validation.

## Error
```
TypeError: Cannot use 'in' operator to search for 'type' in false
    at cleanupSchema (/.../@tim-smart/openapi-gen/main.js:34827:16)
```

## Background
OpenAPI 3.1 adopted JSON Schema 2020-12, which allows boolean schemas. In array validation:
- `"items": false` means no additional items beyond `prefixItems` are allowed
- This is the correct way to define strict tuples in OpenAPI 3.1
- The S2 project uses this pattern in their official OpenAPI spec

## Minimal Reproduction

### 1. Create `minimal-repro.json`:
```json
{
  "openapi": "3.1.0",
  "info": {
    "title": "Minimal Repro API",
    "version": "1.0.0"
  },
  "paths": {
    "/metrics": {
      "get": {
        "operationId": "getMetrics",
        "responses": {
          "200": {
            "description": "Metrics data",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/MetricsResponse"
                }
              }
            }
          }
        }
      }
    }
  },
  "components": {
    "schemas": {
      "MetricsResponse": {
        "type": "object",
        "properties": {
          "values": {
            "type": "array",
            "description": "Array of tuples [timestamp, value]",
            "items": {
              "type": "array",
              "items": false,  // <-- Valid in OpenAPI 3.1, causes crash
              "prefixItems": [
                { "type": "integer" },
                { "type": "number" }
              ]
            }
          }
        }
      }
    }
  }
}
```

### 2. Run the generator:
```bash
npx @tim-smart/openapi-gen -s minimal-repro.json -n TestClient
```

### 3. Observe the error:
```
TypeError: Cannot use 'in' operator to search for 'type' in false
```

## Expected Behavior
The generator should handle boolean schemas correctly:
- `"items": false` should be recognized as valid OpenAPI 3.1 syntax
- Generate proper TypeScript tuple types like `[number, number]`

## Current Workaround
Replace `"items": false` with `"items": {}` (empty schema), though this is semantically different:
- `"items": false` = no additional items allowed (strict tuple)
- `"items": {}` = additional items of any type allowed

## Affected Projects
- S2 StreamStore OpenAPI spec: https://github.com/s2-streamstore/s2-protos/blob/main/s2/v1/openapi.json
- Any OpenAPI 3.1 spec using strict tuple validation

## Suggested Fix
In the `cleanupSchema` function, check if the value is a boolean before using the `in` operator:
```javascript
// Before
if ("type" in schema.items) { ... }

// After
if (typeof schema.items === "object" && schema.items !== null && "type" in schema.items) { ... }
```

## References
- [OpenAPI 3.1 Boolean Schemas](https://spec.openapis.org/oas/v3.1.0#fixed-fields-20)
- [JSON Schema 2020-12 Boolean Schemas](https://json-schema.org/understanding-json-schema/reference/boolean.html)
- [JSON Schema Tuples](https://json-schema.org/understanding-json-schema/reference/array.html#tuple-validation)