*** Settings ***
Documentation       Negative and edge case scenarios for Sauce Labs Android Demo App
...
...                 Synchronization note:
...                 The app sometimes shows a loading overlay after login — especially on
...                 first launch or after clearing cache. The keywords here wait explicitly
...                 for expected elements rather than sleeping, so slow emulators should
...                 still pass without timing issues.

Library             AppiumLibrary
Resource            ../resources/AppCapabilities.robot
Resource            ../resources/MobileKeywords.robot

Suite Setup         Open Sauce Labs Demo App
Suite Teardown      Close App Session

*** Test Cases ***

TC001 - Login With Invalid Credentials Should Show Error
    [Documentation]    Trying to log in with a wrong password — the app should show an error message,
    ...                not navigate to the product list. This also verifies the login form
    ...                doesn't silently fail and drop the user somewhere unexpected.
    [Tags]             negative    login    error-handling
    Wait Until Page Contains Element    accessibility_id=test-Username    timeout=${APP_LOAD_TIMEOUT}
    Input Text    accessibility_id=test-Username    standard_user
    Input Text    accessibility_id=test-Password    wrong_password_123
    Click Element    accessibility_id=test-LOGIN
    # expecting an error message — the app shows a red banner at the bottom of the form
    Wait Until Page Contains Element    xpath=//android.widget.TextView[contains(@text, "Username and password do not match")]    timeout=${ELEMENT_TIMEOUT}
    Page Should Not Contain Element    accessibility_id=test-PRODUCTS
    Log    Login correctly rejected with invalid credentials

TC002 - Locked Out User Cannot Access Product List
    [Documentation]    The app ships with a 'locked_out_user' account that should be blocked.
    ...                Confirming the system actually enforces this and shows a relevant message
    [Tags]             negative    login    access-control
    # clear the fields from the previous test first
    Clear Text    accessibility_id=test-Username
    Clear Text    accessibility_id=test-Password
    Input Text    accessibility_id=test-Username    locked_out_user
    Input Text    accessibility_id=test-Password    secret_sauce
    Click Element    accessibility_id=test-LOGIN
    Wait Until Page Contains Element    xpath=//android.widget.TextView[contains(@text, "Sorry, this user has been locked out")]    timeout=${ELEMENT_TIMEOUT}
    Page Should Not Contain Element    accessibility_id=test-PRODUCTS
    Log    Locked out user correctly blocked from accessing the app

TC003 - Cart Should Remain Empty When No Product Is Added
    [Documentation]    Login successfully then navigate to cart without adding anything.
    ...                Cart badge should not appear and the cart screen should be empty
    [Tags]             negative    cart    edge-case
    Clear Text    accessibility_id=test-Username
    Clear Text    accessibility_id=test-Password
    Login To App    standard_user    secret_sauce
    # going straight to cart without adding any product
    Click Element    accessibility_id=test-Cart
    Wait Until Page Contains Element    accessibility_id=test-CHECKOUT    timeout=${ELEMENT_TIMEOUT}
    # no items should be listed
    ${item_count}=    Run Keyword And Return Status    Page Should Contain Element    xpath=//android.view.ViewGroup[@content-desc="test-Item"]
    Should Not Be True    ${item_count}
    Log    Cart is empty as expected when no product was added

TC004 - App Handles Slow Load Gracefully Without Crashing
    [Documentation]    Simulating slow behavior by reducing network to 3G equivalent is not
    ...                possible without external tools, but we can verify the app doesn't
    ...                crash if we navigate quickly. This test logs in and immediately taps
    ...                the cart before the product list fully renders — verifying no crash.
    [Tags]             negative    synchronization    resilience
    Open Sauce Labs Demo App
    Login To App    standard_user    secret_sauce
    # tap cart right away without waiting for products to fully load
    Run Keyword And Continue On Failure    Click Element    accessibility_id=test-Cart
    # app should not crash — it either goes to cart or stays on products
    ${on_cart}=    Run Keyword And Return Status    Wait Until Page Contains Element    accessibility_id=test-CHECKOUT    timeout=5s
    ${on_products}=    Run Keyword And Return Status    Page Should Contain Element    accessibility_id=test-PRODUCTS
    Should Be True    ${on_cart} or ${on_products}
    Log    App remained stable under rapid navigation
    Close Application
