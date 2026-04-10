# Assignment 1 – Banking UI Automation (Robot Framework)

## Setup

```bash
pip install -r requirements.txt
```

You'll also need ChromeDriver installed and on your PATH, or let webdriver-manager handle it automatically.

## Running the Tests

```bash
# run all test cases
robot tests/TC001_BankManagerFlow.robot

# run by tag (e.g., just the smoke test)
robot --include smoke tests/TC001_BankManagerFlow.robot

# generate report to a specific folder
robot --outputdir results tests/TC001_BankManagerFlow.robot
```

After the run, open `results/report.html` in a browser to see the full test report.

## Why Robot Framework

Robot Framework gives you keyword-driven tests that read like plain English, which makes it easy for both QA engineers and non-technical stakeholders to understand what each test is doing. SeleniumLibrary is mature and handles most browser interactions without needing much custom code.

## Locator Strategy

Primarily XPath, because the Angular app uses `ng-click` directives and placeholder attributes rather than stable HTML IDs. For example:
- `//button[text()='Bank Manager Login']` — matches by visible text
- `//input[@placeholder='First Name']` — attribute-based, more readable than positional XPath
- `//select[@id='userSelect']` — ID used where it's available

## Wait / Synchronization

- Global implicit wait is set at startup so Selenium gives Angular a moment to render
- Explicit `Wait Until Element Is Visible` is used before each section (Add Customer, Customers tab, Open Account) to handle tab transitions
- Alert handling in Robot Framework is synchronous and blocks until the alert appears, so no sleep needed there
