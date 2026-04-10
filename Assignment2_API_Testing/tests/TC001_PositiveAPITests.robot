*** Settings ***
Documentation       API Automation – reqres.in /api/users?page=2
...
...                 All validations are dynamic — nothing is hardcoded except the email we
...                 were specifically asked to check. total_pages is derived from the
...                 actual total and per_page so the tests won't break if the dataset grows.
...
...                 Known Data Observations (not bugs per se, but worth flagging):
...                 1. Requesting page=3 (beyond total_pages=2) returns HTTP 200 with an
...                    empty data array instead of 404. That's inconsistent behavior —
...                    a non-existent page should arguably return an error.
...                 2. The per_page field says 6, and exactly 6 users are returned on page 2.
...                    On page 1 there are also exactly 6. This is fine for now but if total
...                    is ever not divisible by per_page, the last page will have fewer items
...                    and that mismatch needs a separate check.
...                 3. All avatar URLs follow the same CDN pattern and point to real images —
...                    no broken links observed, though this isn't validated at the API level.

Library             RequestsLibrary
Library             Collections
Library             BuiltIn
Resource            ../resources/APIKeywords.robot

Suite Setup         Create API Session

*** Test Cases ***

TC001 - Status Code Should Be 200 For Page 2
    [Documentation]    Most basic check — make sure the endpoint is alive and responding correctly
    [Tags]             smoke    positive    status-code
    ${response}=    Get Users Page    2
    Validate Status Code    ${response}    200

TC002 - Response Schema Contains All Required Top Level Fields
    [Documentation]    Checking the envelope — if a field like total_pages goes missing the
    ...                downstream calcs in TC004 and TC005 would silently break
    [Tags]             positive    schema
    ${response}=    Get Users Page    2
    ${body}=        Parse Response JSON    ${response}
    Validate Top Level Schema Fields    ${body}

TC003 - George Edwards Email Is Present On Page 2
    [Documentation]    Verifying george.edwards@reqres.in appears in the user list
    [Tags]             positive    data-validation
    ${response}=    Get Users Page    2
    ${body}=        Parse Response JSON    ${response}
    Validate Email Exists In Response    ${body}    george.edwards@reqres.in

TC004 - Total Pages Value Is Mathematically Correct
    [Documentation]    total_pages should equal ceil(total / per_page). Validates this dynamically
    ...                so the test stays valid if the dataset ever changes size
    [Tags]             positive    dynamic    pagination
    ${response}=    Get Users Page    2
    ${body}=        Parse Response JSON    ${response}
    Validate Total Pages    ${body}

TC005 - User Count In Data Array Matches Per Page
    [Documentation]    The length of the data array should equal the per_page value the API advertises
    [Tags]             positive    dynamic    consistency
    ${response}=    Get Users Page    2
    ${body}=        Parse Response JSON    ${response}
    Validate User Count Matches Per Page    ${body}

TC006 - All User Objects Have Required Fields
    [Documentation]    Every user in data[] needs id, email, first_name, last_name, avatar.
    ...                Missing any of these would break most consuming applications
    [Tags]             positive    schema    data-validation
    ${response}=    Get Users Page    2
    ${body}=        Parse Response JSON    ${response}
    Validate Required Fields Present For All Users    ${body}

TC007 - Page Number In Response Matches Requested Page
    [Documentation]    The API reflects back the page number — making sure it's not hardcoded
    ...                server-side and always returning 1 or something weird like that
    [Tags]             positive    consistency
    ${response}=    Get Users Page    2
    ${body}=        Parse Response JSON    ${response}
    ${page_in_response}=    Get From Dictionary    ${body}    page
    Should Be Equal As Integers    ${page_in_response}    2

TC008 - Page 1 Also Returns Correct User Count Dynamically
    [Documentation]    Cross-checking page 1 to make sure the dynamic validation works across pages,
    ...                not just for the specific page 2 scenario
    [Tags]             positive    dynamic
    ${response}=    Get Users Page    1
    ${body}=        Parse Response JSON    ${response}
    Validate User Count Matches Per Page    ${body}
    Validate Total Pages    ${body}
    Validate Top Level Schema Fields    ${body}
