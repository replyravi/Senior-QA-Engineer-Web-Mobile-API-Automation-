# Assignment 5 – Mobile Automation (Appium + Robot Framework)

## Prerequisites

- Java JDK 11+
- Android Studio with an AVD (emulator) configured — API level 30+ works fine
- Appium 2.x installed globally: `npm install -g appium`
- UiAutomator2 driver: `appium driver install uiautomator2`
- Python 3.9+

## Setup

1. Download the Sauce Labs Android Demo App APK from:
   `https://github.com/saucelabs/sample-app-mobile/releases`
   Place the APK in the `apps/` folder at the root of this assignment.

2. Install Python dependencies:
   ```bash
   pip install -r requirements.txt
   ```

3. Start your Android emulator from Android Studio (or via `emulator -avd <name>`)

4. Start Appium server:
   ```bash
   appium server --port 4723
   ```

## Running the Tests

```bash
# run the happy path add-to-cart flow
robot tests/TC001_AddToCart.robot

# run negative scenarios
robot tests/TC002_NegativeScenario.robot

# run everything with a results folder
robot --outputdir results tests/
```

## Framework Structure

```
Assignment5_Mobile_Appium/
├── tests/
│   ├── TC001_AddToCart.robot         main flow
│   └── TC002_NegativeScenario.robot  negative and edge cases
├── resources/
│   ├── MobileKeywords.robot          reusable keywords
│   └── AppCapabilities.robot         device/app config and variables
├── apps/                             place APK here
├── requirements.txt
└── README.md
```

## Appium Capabilities Used

| Capability        | Value                                      | Reason                                      |
|-------------------|--------------------------------------------|---------------------------------------------|
| platformName      | Android                                    | Target platform                             |
| platformVersion   | 12                                         | Matches the AVD API level                   |
| deviceName        | emulator-5554                              | Default emulator name                       |
| automationName    | UiAutomator2                               | Best driver for modern Android automation   |
| app               | path to APK                                | Installs/launches the app fresh             |
| appPackage        | com.swaglabsmobileapp                      | Used by Appium to identify the running app  |
| appActivity       | com.swaglabsmobileapp.MainActivity         | Entry point activity                        |
| noReset           | false                                      | Fresh app state for each run                |

## Locator Strategy

Accessibility ID is used wherever the app provides `content-desc` attributes (most major elements), as it's more stable than XPath and doesn't break on layout changes. XPath is used only when matching by product name within a list, where a dynamic compound selector is needed.

## Wait / Synchronization

- `Wait Until Element Is Visible` and `Wait Until Page Contains Element` are used before every interaction
- APP_LOAD_TIMEOUT (30s) gives the emulator enough time on first launch
- ELEMENT_TIMEOUT (20s) is used for in-app navigation where the UI is already loaded
- No `Sleep` keywords used anywhere in the suite — all waiting is element-based
