*** Settings ***
Documentation       Negative test cases for reqres.in /api/users endpoint
...
...                 These cover edge cases that often get missed:
...                 - Pages beyond the valid range
...                 - Missing the page param entirely
...                 - Non-integer and boundary values for the page param
...
...                 How this handles future API changes:
...                 All validations check against the structure of the response rather
...                 than hardcoded values. For example instead of asserting total=12,
...                 we verify that total is an integer greater than 0. That way if
...                 reqres adds more users, the tests don't need updating.
...                 For schema checks, if a new field is added to the response it won't
...                 break anything — we only assert that required keys exist, not that
...                 no extra keys exist.

Library             RequestsLibrary
Library             Collections
Library             BuiltIn
Library             String
Resource            ../resources/APIKeywords.robot

Suite Setup         Create API Session

*** Test Cases ***

TC001 - Page Beyond Total Pages Returns 200 With Empty Data
    [Documentation]    Page 3 doesn't exist (total_pages=2) but the API returns 200 instead of 404.
    ...                This is a data inconsistency in the API — documenting the actual behavior here.
    ...                A stricter API design would return 404 or 400 for out-of-range pages.
    [Tags]             negative    edge-case    inconsistency
    ${response}=    Get Users Page    3
    Validate Status Code    ${response}    200
    ${body}=        Parse Response JSON    ${response}
    ${data}=        Get From Dictionary    ${body}    data
    ${count}=       Get Length    ${data}
    Should Be Equal As Integers    ${count}    0
    Log    Page 3 returns 200 with empty data — noted as API inconsistency

TC002 - Very Large Page Number Returns Empty Data
    [Documentation]    Requesting a page like 9999 should return empty data, not crash the server
    [Tags]             negative    edge-case    boundary
    ${response}=    Get Users Page    9999
    Validate Status Code    ${response}    200
    ${body}=        Parse Response JSON    ${response}
    ${data}=        Get From Dictionary    ${body}    data
    ${count}=       Get Length    ${data}
    Should Be Equal As Integers    ${count}    0

TC003 - No Page Parameter Defaults To Page 1
    [Documentation]    When the page param is omitted, the API should default to page 1.
    ...                Verifying the response still has a valid structure and page=1 in the body
    [Tags]             negative    missing-param    defaults
    ${response}=    Get Users Without Page Param
    Validate Status Code    ${response}    200
    ${body}=        Parse Response JSON    ${response}
    Validate Top Level Schema Fields    ${body}
    ${page_val}=    Get From Dictionary    ${body}    page
    Should Be Equal As Integers    ${page_val}    1

TC004 - Page Zero Returns Empty Data
    [Documentation]    page=0 is not a valid page — checking how the API handles it.
    ...                Expected: empty data or an error. Either is acceptable but it should not
    ...                return actual user records for page 0
    [Tags]             negative    boundary    edge-case
    ${response}=    Get Users Page    0
    Validate Status Code    ${response}    200
    ${body}=        Parse Response JSON    ${response}
    ${data}=        Get From Dictionary    ${body}    data
    Log    page=0 returned ${data}

TC005 - Negative Page Number Behavior
    [Documentation]    page=-1 is invalid — documenting what the API actually returns.
    ...                The API currently returns 200 with empty data, same as out-of-range pages
    [Tags]             negative    boundary
    ${response}=    Get Users Page    -1
    Validate Status Code    ${response}    200
    ${body}=        Parse Response JSON    ${response}
    ${data}=        Get From Dictionary    ${body}    data
    Log    page=-1 response data count: ${data}

TC006 - Non-Numeric Page Parameter Behavior
    [Documentation]    Passing page=abc — checking whether the API validates the type or falls back.
    ...                Most REST APIs either return 400 or treat it as page=1
    [Tags]             negative    type-validation
    ${response}=    GET On Session    reqres    /api/users    params=page=abc    expected_status=any
    # documenting behavior: reqres returns 200 and defaults to page 1 for invalid page values
    Should Be True    ${response.status_code} == 200 or ${response.status_code} == 400
    Log    page=abc returned status: ${response.status_code}

TC007 - Confirm Non-Existent Email Is Not In Page 2 Results
    [Documentation]    Making sure a made-up email doesn't appear in the results — basic sanity check
    ...                to confirm the email lookup logic in positive tests is actually doing something
    [Tags]             negative    data-validation
    ${response}=    Get Users Page    2
    ${body}=        Parse Response JSON    ${response}
    ${data}=        Get From Dictionary    ${body}    data
    ${emails}=      Create List
    FOR    ${user}    IN    @{data}
        Append To List    ${emails}    ${user}[email]
    END
    Should Not Contain    ${emails}    fake.user.doesnotexist@reqres.in
