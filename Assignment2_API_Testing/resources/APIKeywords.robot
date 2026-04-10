*** Settings ***
Library     RequestsLibrary
Library     Collections
Library     BuiltIn
Library     String
Library     JSONLibrary

*** Variables ***
${BASE_URL}         https://reqres.in
${USERS_ENDPOINT}   /api/users
# Sign up free at https://reqres.in and grab your key from https://app.reqres.in/api-keys
# Or pass at runtime:  robot --variable API_KEY:your-key-here tests/
${API_KEY}          pub_6546d612b0ffae28935e8bf3b9cfeac313ce45803a8326f67e1400f18a4f310d

*** Keywords ***
Create API Session
    ${headers}=    Create Dictionary    x-api-key=${API_KEY}
    Create Session    reqres    ${BASE_URL}    verify=True    headers=${headers}

Get Users Page
    [Arguments]    ${page}
    ${response}=    GET On Session    reqres    ${USERS_ENDPOINT}    params=page=${page}    expected_status=any
    RETURN    ${response}

Get Users Without Page Param
    ${response}=    GET On Session    reqres    ${USERS_ENDPOINT}    expected_status=any
    RETURN    ${response}

Validate Status Code
    [Arguments]    ${response}    ${expected_code}
    Should Be Equal As Integers    ${response.status_code}    ${expected_code}

Parse Response JSON
    [Arguments]    ${response}
    ${body}=    Set Variable    ${response.json()}
    RETURN    ${body}

Validate Total Pages
    [Arguments]    ${body}
    # total_pages should always equal ceil(total / per_page), not just a hardcoded number
    ${total}=         Get From Dictionary    ${body}    total
    ${per_page}=      Get From Dictionary    ${body}    per_page
    ${total_pages}=   Get From Dictionary    ${body}    total_pages

    # doing the math ourselves to catch if the API ever starts lying about this value
    ${expected_pages}=    Evaluate    math.ceil(${total} / ${per_page})    modules=math
    Should Be Equal As Integers    ${total_pages}    ${expected_pages}
    Log    total=${total}, per_page=${per_page}, total_pages=${total_pages} — checks out

Validate User Count Matches Per Page
    [Arguments]    ${body}
    ${per_page}=    Get From Dictionary    ${body}    per_page
    ${data}=        Get From Dictionary    ${body}    data
    ${actual_count}=    Get Length    ${data}
    # data list length must match per_page — if these drift apart the pagination is broken
    Should Be Equal As Integers    ${actual_count}    ${per_page}
    Log    ${actual_count} users in data matches per_page=${per_page}

Validate Email Exists In Response
    [Arguments]    ${body}    ${expected_email}
    ${data}=    Get From Dictionary    ${body}    data
    ${emails}=    Create List
    FOR    ${user}    IN    @{data}
        Append To List    ${emails}    ${user}[email]
    END
    Should Contain    ${emails}    ${expected_email}
    Log    Found ${expected_email} in the user list

Validate Required Fields Present For All Users
    [Arguments]    ${body}
    ${data}=    Get From Dictionary    ${body}    data
    FOR    ${user}    IN    @{data}
        Dictionary Should Contain Key    ${user}    id
        Dictionary Should Contain Key    ${user}    email
        Dictionary Should Contain Key    ${user}    first_name
        Dictionary Should Contain Key    ${user}    last_name
        Dictionary Should Contain Key    ${user}    avatar
    END
    Log    All user objects contain the expected fields

Validate Top Level Schema Fields
    [Arguments]    ${body}
    # these top-level keys should always exist regardless of what page we request
    Dictionary Should Contain Key    ${body}    page
    Dictionary Should Contain Key    ${body}    per_page
    Dictionary Should Contain Key    ${body}    total
    Dictionary Should Contain Key    ${body}    total_pages
    Dictionary Should Contain Key    ${body}    data
    Dictionary Should Contain Key    ${body}    support
