*** Variables ***
# Appium server
${APPIUM_URL}               http://localhost:4723

# Android emulator capabilities
${PLATFORM_NAME}            Android
${PLATFORM_VERSION}         12
${DEVICE_NAME}              emulator-5554
${AUTOMATION_NAME}          UiAutomator2

# Sauce Labs demo app — download from:
# https://github.com/saucelabs/sample-app-mobile/releases
${APP_PATH}                 ${CURDIR}/../../apps/Android.SauceLabs.Mobile.Sample.app.2.7.1.apk

# How long to wait for elements before failing
${ELEMENT_TIMEOUT}          20s
${APP_LOAD_TIMEOUT}         30s

# Product used in the add-to-cart test
${PRODUCT_NAME}             Sauce Labs Backpack
