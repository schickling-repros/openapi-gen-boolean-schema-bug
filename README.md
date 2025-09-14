# @tim-smart/openapi-gen - Boolean Schema Bug Reproduction

This repository contains a minimal reproduction case for a bug in @tim-smart/openapi-gen where the generator crashes on valid OpenAPI 3.1 specifications that use boolean schemas (`"items": false`).

## The Issue

OpenAPI 3.1 adopted JSON Schema 2020-12, which allows boolean schemas. When defining strict tuples, `"items": false` is used to indicate no additional items are allowed beyond those defined in `prefixItems`. However, the generator crashes with:

```
TypeError: Cannot use 'in' operator to search for 'type' in false
```

## Quick Start

```bash
# Clone this repo
git clone https://github.com/schickling-repros/openapi-gen-boolean-schema-bug.git
cd openapi-gen-boolean-schema-bug

# Run the reproduction
./reproduce.sh
```

## Files

- **`minimal-repro.json`** - Minimal OpenAPI 3.1 spec with `"items": false` that triggers the error
- **`minimal-repro-workaround.json`** - Same spec with `"items": {}` workaround that works
- **`reproduce.sh`** - Script that demonstrates both the failure and workaround
- **`bug-report.md`** - Detailed bug report with background and references

## Example Schema

The problematic schema pattern:
```json
{
  "type": "array",
  "items": {
    "type": "array",
    "items": false,  // <-- Valid in OpenAPI 3.1, causes crash
    "prefixItems": [
      { "type": "integer" },
      { "type": "number" }
    ]
  }
}
```

This defines an array of tuples `[integer, number]` with no additional items allowed.

## Workaround

Replace `"items": false` with `"items": {}`:
```json
{
  "type": "array",
  "items": {
    "type": "array",
    "items": {},  // <-- Works but semantically different
    "prefixItems": [
      { "type": "integer" },
      { "type": "number" }
    ]
  }
}
```

Note: This workaround changes the semantics - `{}` allows additional items of any type, while `false` strictly forbids them.

## Real-World Impact

This affects projects using OpenAPI 3.1 with strict tuple validation, including:
- [S2 StreamStore](https://github.com/s2-streamstore/s2-protos/blob/main/s2/v1/openapi.json)

## References

- [OpenAPI 3.1 Boolean Schemas](https://spec.openapis.org/oas/v3.1.0#fixed-fields-20)
- [JSON Schema 2020-12 Boolean Schemas](https://json-schema.org/understanding-json-schema/reference/boolean.html)
- [JSON Schema Tuple Validation](https://json-schema.org/understanding-json-schema/reference/array.html#tuple-validation)