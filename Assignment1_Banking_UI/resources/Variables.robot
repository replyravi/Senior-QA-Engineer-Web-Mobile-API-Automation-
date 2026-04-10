*** Variables ***
# Application entry point
${BASE_URL}             https://www.globalsqa.com/angularJs-protractor/BankingProject/#/login
${EXPECTED_MGR_URL}     BankingProject/#/manager

${BROWSER}              chrome
${TIMEOUT}              15s
${IMPLICIT_WAIT}        10s

# Test data for adding a new customer
${FIRST_NAME}           James
${LAST_NAME}            Carter
${POST_CODE}            WC2N5DU

# Currency selection for Open Account
${CURRENCY}             Pound
