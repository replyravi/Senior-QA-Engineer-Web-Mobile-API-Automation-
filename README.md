# Senior QA Automation Engineer – Technical Assignment
**Submitted by:** Ravi Singh

---

## Project Structure

```
QA_Assignment_Ravi/
├── Assignment1_Banking_UI/       Robot Framework + SeleniumLibrary — Web UI automation
├── Assignment2_API_Testing/      Robot Framework + RequestsLibrary + Postman — REST API automation
├── Assignment3_SQL/              SQL queries for employee salary data
├── Assignment4_TestCaseDesign/   Test case design for Beneficiary Distribution System
└── Assignment5_Mobile_Appium/    Robot Framework + AppiumLibrary — Android mobile automation
```

---

## Quick Setup (All Assignments)

```bash
# Assignment 1 & 2 shared dependencies
pip install robotframework robotframework-seleniumlibrary robotframework-requests robotframework-jsonlibrary

# Assignment 5 additional
pip install robotframework-appiumlibrary Appium-Python-Client
```

---

## Running Each Assignment

```bash
# Assignment 1 – Banking UI
cd Assignment1_Banking_UI
robot tests/TC001_BankManagerFlow.robot

# Assignment 2 – API Tests (requires API key — sign up free at https://reqres.in)
cd Assignment2_API_Testing
robot --variable API_KEY:your-key-here tests/

# Assignment 5 – Mobile (start Appium + emulator first)
cd Assignment5_Mobile_Appium
robot tests/
```

Reports are generated as `log.html` and `report.html` in the working directory after each run.

---

## Assignment Notes

- **Assignment 2** includes a Postman collection (`ReqRes_API_Tests.postman_collection.json`) — import it into Postman to run the same 15 test cases via Collection Runner
- **Assignment 3** is a pure SQL file — no runtime setup needed
- **Assignment 4** is a Markdown document with test case design, bug analysis, and UI/API/DB validation strategy
- **Assignment 5** requires the Sauce Labs APK placed in `Assignment5_Mobile_Appium/apps/` and Appium 2.x running on port 4723
