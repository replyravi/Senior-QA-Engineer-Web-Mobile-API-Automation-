*** Settings ***
Library     SeleniumLibrary
Resource    Variables.robot

*** Keywords ***
Open Banking Application
    Open Browser    ${BASE_URL}    ${BROWSER}
    Maximize Browser Window
    Set Selenium Implicit Wait    ${IMPLICIT_WAIT}
    Wait Until Element Is Visible    xpath=//button[text()='Bank Manager Login']    timeout=${TIMEOUT}

Click Bank Manager Login And Validate URL
    Click Button    xpath=//button[text()='Bank Manager Login']
    Wait Until Location Contains    ${EXPECTED_MGR_URL}    timeout=${TIMEOUT}
    ${current_url}=    Get Location
    Should Contain    ${current_url}    ${EXPECTED_MGR_URL}
    Log    URL validated: ${current_url}

Navigate To Add Customer Tab
    Click Button    xpath=//button[@ng-click='addCust()']
    Wait Until Element Is Visible    xpath=//input[@placeholder='First Name']    timeout=${TIMEOUT}

Fill And Submit Customer Form
    [Arguments]    ${first_name}    ${last_name}    ${post_code}
    Input Text    xpath=//input[@placeholder='First Name']    ${first_name}
    Input Text    xpath=//input[@placeholder='Last Name']     ${last_name}
    Input Text    xpath=//input[@placeholder='Post Code']     ${post_code}
    Click Button    xpath=//button[text()='Add Customer']
    # the popup shows the new customer ID — accept it and move on
    ${alert_text}=    Handle Alert
    Log    Alert message: ${alert_text}
    Should Contain    ${alert_text}    Customer added successfully

Navigate To Customers Tab And Validate Customer
    [Arguments]    ${first_name}    ${last_name}
    Click Button    xpath=//button[@ng-click='showCust()']
    Wait Until Element Is Visible    xpath=//table[@class='table table-bordered table-striped']    timeout=${TIMEOUT}
    # search box helps narrow down the result faster instead of scanning all rows
    ${search_box}=    Run Keyword And Return Status    Element Should Be Visible    xpath=//input[@placeholder='Search Customer']
    Run Keyword If    ${search_box}    Input Text    xpath=//input[@placeholder='Search Customer']    ${first_name}
    Page Should Contain    ${first_name}
    Page Should Contain    ${last_name}

Navigate To Open Account Tab
    Click Button    xpath=//button[@ng-click='openAccount()']
    Wait Until Element Is Visible    xpath=//select[@id='userSelect']    timeout=${TIMEOUT}

Select Customer And Currency Then Process
    [Arguments]    ${first_name}    ${last_name}    ${currency}
    ${full_name}=    Set Variable    ${first_name} ${last_name}
    Select From List By Label    xpath=//select[@id='userSelect']    ${full_name}
    Select From List By Label    xpath=//select[@id='currency']      ${currency}
    Click Button    xpath=//button[text()='Process']

Verify Account Created Alert
    ${alert_msg}=    Handle Alert
    Log    Account alert: ${alert_msg}
    Should Contain    ${alert_msg}    Account created successfully with account Number

Close Browser Session
    Close Browser
