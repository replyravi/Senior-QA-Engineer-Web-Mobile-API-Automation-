# Assignment 2 – API Automation (Robot Framework + Postman)

## Setup

```bash
pip install -r requirements.txt
```

### API Key (required)

reqres.in now requires an `x-api-key` header on every request. Sign up free at https://reqres.in and copy your key from https://app.reqres.in/api-keys.

Either edit `resources/APIKeywords.robot` and replace `YOUR_API_KEY_HERE`, or pass the key at runtime:

```bash
robot --variable API_KEY:your-key-here tests/
```

## Running the Tests

```bash
# run all API tests
robot --variable API_KEY:your-key-here tests/

# run just positive tests
robot --variable API_KEY:your-key-here tests/TC001_PositiveAPITests.robot

# run just negative tests
robot --variable API_KEY:your-key-here tests/TC002_NegativeAPITests.robot

# run with output folder
robot --variable API_KEY:your-key-here --outputdir results tests/
```

## Postman Collection

A Postman collection (`ReqRes_API_Tests.postman_collection.json`) is included with the same 15 test cases (8 positive + 7 negative). To use it:

1. Import the collection into Postman
2. The `api_key` variable is set inside the collection — update it with your own key if needed
3. Run the full collection via Postman's Collection Runner

## Data Inconsistencies Identified

After testing the reqres.in API, here's what I found that's worth flagging:

**1. Out-of-range pages return 200 instead of an error**
Requesting page=3 (when total_pages=2) returns HTTP 200 with an empty data array. This is inconsistent — a proper REST API should return 404 or 400 for pages that don't exist. Right now the API silently returns nothing and the caller has no way to tell if they made a mistake or if the page just happens to be empty.

**2. Page 0 and negative pages don't return an error**
Same issue as above — the API accepts clearly invalid values without complaining.

**3. Non-integer page values are silently accepted**
Passing `page=abc` doesn't return a 400 validation error. The API appears to default to page 1. Input validation at the API level should reject non-numeric page values.

**4. Avatar URLs are external CDN links — not validated by the API**
The avatar field in each user object is a URL pointing to an external image host. The API has no way to know if those URLs are still valid, which could cause silent failures in UI applications consuming this API.

## How the Tests Handle Future Schema Changes

- `total_pages` is always verified by computing `ceil(total / per_page)` from the actual response values rather than asserting it equals 2
- User count in `data[]` is verified against the `per_page` field from the same response
- Schema checks verify that required keys **exist** — they don't assert that no other keys exist, so new fields added to the API won't break anything
- The only hardcoded value is `george.edwards@reqres.in` because that was a specific requirement of the assignment
