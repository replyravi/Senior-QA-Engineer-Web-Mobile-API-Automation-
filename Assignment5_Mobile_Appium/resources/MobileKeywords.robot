*** Settings ***
Library     AppiumLibrary
Resource    AppCapabilities.robot

*** Keywords ***
Open Sauce Labs Demo App
    [Documentation]    Starts the app on the emulator with UiAutomator2
    Open Application    ${APPIUM_URL}
    ...                 platformName=${PLATFORM_NAME}
    ...                 platformVersion=${PLATFORM_VERSION}
    ...                 deviceName=${DEVICE_NAME}
    ...                 automationName=${AUTOMATION_NAME}
    ...                 app=${APP_PATH}
    ...                 appPackage=com.swaglabsmobileapp
    ...                 appActivity=com.swaglabsmobileapp.MainActivity
    ...                 noReset=false
    # waiting for the app to load before touching anything
    Wait Until Page Contains Element    accessibility_id=test-Username    timeout=${APP_LOAD_TIMEOUT}

Login To App
    [Arguments]    ${username}=standard_user    ${password}=secret_sauce
    Input Text    accessibility_id=test-Username    ${username}
    Input Text    accessibility_id=test-Password    ${password}
    Click Element    accessibility_id=test-LOGIN
    Wait Until Page Contains Element    accessibility_id=test-PRODUCTS    timeout=${ELEMENT_TIMEOUT}

Verify Product List Loaded
    Page Should Contain Element    accessibility_id=test-PRODUCTS
    Log    Product list screen is visible

Get Product Price From List
    [Arguments]    ${product_name}
    # grabbing the price before adding to cart so we can validate it matches in cart
    ${price_xpath}=    Set Variable    //android.widget.TextView[@content-desc="test-Item title" and @text="${product_name}"]/following-sibling::android.view.ViewGroup//android.widget.TextView[@content-desc="test-Price"]
    ${price}=    Get Text    xpath=${price_xpath}
    RETURN    ${price}

Add Product To Cart
    [Arguments]    ${product_name}
    # tap the add to cart button next to the specific product
    ${add_btn_xpath}=    Set Variable    //android.widget.TextView[@content-desc="test-Item title" and @text="${product_name}"]/ancestor::android.view.ViewGroup[@content-desc="test-Item"]//android.view.ViewGroup[@content-desc="test-ADD TO CART"]
    Wait Until Element Is Visible    xpath=${add_btn_xpath}    timeout=${ELEMENT_TIMEOUT}
    Click Element    xpath=${add_btn_xpath}
    Log    Clicked add to cart for: ${product_name}

Navigate To Cart
    Click Element    accessibility_id=test-Cart
    Wait Until Page Contains Element    accessibility_id=test-CHECKOUT    timeout=${ELEMENT_TIMEOUT}

Verify Product In Cart
    [Arguments]    ${product_name}    ${expected_price}
    # checking both name and price to catch cases where the wrong item lands in the cart
    Page Should Contain Element    xpath=//android.widget.TextView[@text="${product_name}"]
    ${cart_price}=    Get Text    xpath=//android.widget.TextView[@text="${product_name}"]/ancestor::android.view.ViewGroup[@content-desc="test-Item"]//android.widget.TextView[@content-desc="test-Price"]
    Should Be Equal    ${cart_price}    ${expected_price}
    Log    Cart contains '${product_name}' at ${cart_price}

Verify Cart Item Count
    [Arguments]    ${expected_count}
    ${badge}=    Get Text    xpath=//android.view.ViewGroup[@content-desc="test-Cart"]/android.widget.TextView
    Should Be Equal As Integers    ${badge}    ${expected_count}
    Log    Cart badge shows ${badge} item(s)

Close App Session
    Close Application
