*** Settings ***
Documentation       Banking Project - Bank Manager end to end flow
...                 Tool chosen: Robot Framework + SeleniumLibrary
...
...                 Why Robot Framework?
...                 I went with Robot Framework for this because it gives you readable
...                 keyword-driven tests that non-technical stakeholders can actually follow,
...                 which saves a lot of back-and-forth in reviews. SeleniumLibrary has solid
...                 Angular support, and since this app uses AngularJS, the built-in waits
...                 handle the async rendering well without needing too many custom workarounds.
...                 It also integrates cleanly into CI pipelines without much configuration overhead.
...
...                 Locator Strategy:
...                 Mostly XPath with some attribute-based selectors. XPath was the practical
...                 choice here because the app uses AngularJS ng-click attributes and
...                 doesn't have stable IDs on all interactive elements.
...
...                 Waits/Synchronization:
...                 Used 'Wait Until Element Is Visible' before interacting with each section.
...                 Also set an implicit wait globally so Selenium gives Angular a moment to
...                 render before failing on lookups. Alert handling is synchronous so no
...                 special treatment needed there.

Library             SeleniumLibrary
Resource            ../resources/Variables.robot
Resource            ../resources/BankingKeywords.robot

Suite Setup         Open Banking Application
Suite Teardown      Close Browser Session

*** Test Cases ***
TC001 - Bank Manager Login And Validate URL
    [Documentation]    Clicking Bank Manager Login and verifying the manager URL loads correctly
    [Tags]             smoke    login    manager
    Click Bank Manager Login And Validate URL

TC002 - Add New Customer Via Bank Manager
    [Documentation]    Navigate to Add Customer, fill the form, and confirm the success alert
    [Tags]             regression    add-customer
    Navigate To Add Customer Tab
    Fill And Submit Customer Form    ${FIRST_NAME}    ${LAST_NAME}    ${POST_CODE}

TC003 - Verify New Customer Appears In Customers List
    [Documentation]    Go to the Customers table and confirm the newly added customer is visible
    [Tags]             regression    customers-list
    Navigate To Customers Tab And Validate Customer    ${FIRST_NAME}    ${LAST_NAME}

TC004 - Open Account With Pound Currency For New Customer
    [Documentation]    Open an account for the new customer and select Pound as the currency
    [Tags]             regression    open-account
    Navigate To Open Account Tab
    Select Customer And Currency Then Process    ${FIRST_NAME}    ${LAST_NAME}    ${CURRENCY}
    Verify Account Created Alert
