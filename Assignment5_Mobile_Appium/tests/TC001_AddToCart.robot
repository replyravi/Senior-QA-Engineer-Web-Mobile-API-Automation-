*** Settings ***
Documentation       Mobile Automation – Sauce Labs Android Demo App
...
...                 Flow: Launch → Login → Product list → Add Sauce Labs Backpack → Cart → Validate
...
...                 Tool: Robot Framework + AppiumLibrary
...                 Language: Python/Robot Framework hybrid
...
...                 Locator Strategy:
...                 Accessibility ID is the first choice throughout this suite. The Sauce Labs
...                 demo app uses content-desc attributes on most major UI elements, so
...                 accessibility_id=test-PRODUCTS, test-ADD TO CART, test-Cart etc. are stable
...                 and don't depend on layout position. XPath is used only where Accessibility ID
...                 isn't available — specifically for targeting a product by name within a list.
...
...                 Wait / Synchronization:
...                 All interactions use 'Wait Until Element Is Visible' or
...                 'Wait Until Page Contains Element' before clicking or reading text.
...                 No hardcoded sleeps — if the app is slow, the timeout absorbs it
...                 without making the test unnecessarily slow when things are fast.
...                 APP_LOAD_TIMEOUT (30s) is separate from ELEMENT_TIMEOUT (20s) so
...                 the initial app startup gets more breathing room.

Library             AppiumLibrary
Resource            ../resources/AppCapabilities.robot
Resource            ../resources/MobileKeywords.robot

Suite Setup         Open Sauce Labs Demo App
Suite Teardown      Close App Session

*** Test Cases ***

TC001 - Login To The App With Valid Credentials
    [Documentation]    Standard_user login — the most common valid scenario
    [Tags]             smoke    login
    Login To App    standard_user    secret_sauce

TC002 - Verify Product List Screen Loads
    [Documentation]    After login, confirm the product list is visible before trying to interact
    [Tags]             smoke    products
    Verify Product List Loaded

TC003 - Capture Product Price Before Adding To Cart
    [Documentation]    Storing the price so the cart validation doesn't rely on a hardcoded value
    [Tags]             regression    cart
    ${price}=    Get Product Price From List    ${PRODUCT_NAME}
    Set Suite Variable    ${CAPTURED_PRICE}    ${price}
    Log    Price for ${PRODUCT_NAME} is ${price}

TC004 - Add Sauce Labs Backpack To Cart
    [Documentation]    Tapping the ADD TO CART button for the Backpack product
    [Tags]             regression    cart
    Add Product To Cart    ${PRODUCT_NAME}

TC005 - Cart Badge Shows One Item
    [Documentation]    The cart icon badge should update to 1 after adding one product
    [Tags]             regression    cart    validation
    Verify Cart Item Count    1

TC006 - Navigate To Cart Screen
    [Documentation]    Tapping the cart icon to open the cart view
    [Tags]             regression    cart    navigation
    Navigate To Cart

TC007 - Verify Backpack Is In The Cart With Correct Price
    [Documentation]    Checking both the product name and price match what was shown on the list screen
    [Tags]             regression    cart    validation
    Verify Product In Cart    ${PRODUCT_NAME}    ${CAPTURED_PRICE}
