# Assignment 4 – Test Case Design: Beneficiary Distribution System

---

## Dataset

| ID  | Name  | Age | Status   | Entitlement | Distribution Date | Attendance | Remarks |
|-----|-------|-----|----------|-------------|-------------------|------------|---------|
| 101 | Paul  | 34  | Active   | Yes         | 10-Mar            | Present    | –       |
| 102 | Mike  | 65  | Active   | Yes         | 10-Mar            | Absent     | Sick    |
| 103 | Karim | 12  | Active   | No          | 10-Mar            | Present    | –       |
| 104 | Kate  | 45  | Inactive | Yes         | 10-Mar            | Present    | –       |
| 105 | Jerry | 29  | Active   | Yes         | Null              | Present    | –       |
| 106 | Mark  | 38  | Active   | Yes         | 10-Mar            | Null       | –       |

**Business Rules:**
1. Status must be **Active**
2. Entitlement must be **Yes**
3. Attendance must be **Present**
4. Distribution Date must **not be NULL**

---

## Task 1 – Valid and Invalid Record Analysis

| ID  | Name  | Valid? | Reason                                                            |
|-----|-------|--------|-------------------------------------------------------------------|
| 101 | Paul  | ✅ Valid | All four rules satisfied — should receive distribution           |
| 102 | Mike  | ❌ Invalid | Attendance = Absent. Rule 3 violated                           |
| 103 | Karim | ❌ Invalid | Entitlement = No. Rule 2 violated                              |
| 104 | Kate  | ❌ Invalid | Status = Inactive. Rule 1 violated                             |
| 105 | Jerry | ❌ Invalid | Distribution Date = NULL. Rule 4 violated                      |
| 106 | Mark  | ❌ Invalid | Attendance = NULL. Cannot be treated as Present. Rule 3 violated |

**Result: Only ID 101 (Paul) qualifies for distribution under the current ruleset.**

---

## Task 2 – Test Cases Based on This Dataset

> These are dataset-specific, not generic. Each test case maps directly to a record or a combination of conditions visible in the data.

---

**TC_DIST_001 – Valid beneficiary receives distribution**

- Pre-condition: Paul (ID 101) is Active, Entitlement=Yes, Attendance=Present, Date=10-Mar
- Steps: Trigger distribution for 10-Mar; check Paul's record
- Expected: Distribution processed and recorded for ID 101
- Layer: UI (beneficiary shows as distributed), API (POST distribution returns success for ID 101), DB (distribution record inserted with ID 101)

---

**TC_DIST_002 – Absent beneficiary should NOT receive distribution even if Active and entitled**

- Pre-condition: Mike (ID 102) has Remarks="Sick", Attendance=Absent
- Steps: Trigger distribution for 10-Mar; verify Mike's status
- Expected: ID 102 excluded from distribution. System should not create a distribution record for Mike
- Layer: API (Mike not in distribution payload), DB (no row inserted for ID 102 in distribution table)

---

**TC_DIST_003 – Inactive beneficiary with entitlement and attendance should be blocked**

- Pre-condition: Kate (ID 104) is Inactive despite being Present and having Entitlement=Yes
- Steps: Trigger distribution; check Kate's record
- Expected: ID 104 excluded. Status check should happen before checking attendance
- Layer: API (validation returns error for inactive users), DB (no record for ID 104)

---

**TC_DIST_004 – Beneficiary without entitlement should be blocked regardless of attendance**

- Pre-condition: Karim (ID 103) is Active and Present but Entitlement=No
- Steps: Trigger distribution; check Karim's record
- Expected: ID 103 excluded. The UI should ideally show a reason or disable the process button for this user
- Layer: UI (Karim not in eligible list), API (returns 400 or excluded status for ID 103), DB (no insert)

---

**TC_DIST_005 – NULL Distribution Date blocks processing for that record**

- Pre-condition: Jerry (ID 105) has no distribution date assigned
- Steps: Attempt distribution run; verify Jerry is not processed
- Expected: System skips or rejects ID 105 with a clear error about missing date. Processing should not silently ignore it
- Layer: API (Jerry's record returns a validation error about NULL date), DB (no distribution record created)

---

**TC_DIST_006 – NULL Attendance should be treated as non-Present and excluded**

- Pre-condition: Mark (ID 106) has Attendance=NULL
- Steps: Trigger distribution; check Mark's status
- Expected: NULL attendance is not equivalent to Present — ID 106 excluded
- Layer: API (Mark not processed), DB (no insert), UI (Mark should not appear as eligible)

---

**TC_DIST_007 – Only one beneficiary gets processed in this dataset**

- Steps: Run distribution for 10-Mar against the full dataset
- Expected: Exactly 1 distribution record created (for ID 101 Paul only)
- Layer: DB (SELECT COUNT from distribution table for 10-Mar = 1)

---

## Task 3 – Edge Cases from This Dataset

**EC_001 – Minor in the system**
Karim (ID 103) is 12 years old. Depending on the program rules, a minor receiving distribution may require parental consent or a guardian record. The system doesn't appear to have an age validation field and there's no flag in the data. Worth raising with the product team whether age-based eligibility is missing.

**EC_002 – NULL vs empty string for Attendance**
The system stores NULL for Mark's attendance. If the UI sends an empty string instead of NULL, the DB comparison might differ. Need to verify how the backend treats `""` vs `NULL` for the attendance field — they might produce different behavior in queries.

**EC_003 – Absence with a reason (Sick leave)**
Mike is absent but has a Remarks field indicating illness. Some distribution systems have exceptions for sick leave. The current rules don't mention this but it's a real edge case that the business team should clarify — should sickness be treated differently from unexplained absence?

**EC_004 – Distribution date stored as string, not typed date**
The dates in the dataset appear as "10-Mar" which is not a standard date format (missing year). This could cause ambiguity at year boundaries and is inconsistent with proper date storage. If this is the actual format in the DB, it could break date comparisons and ordering.

**EC_005 – No upper age limit defined**
Mike is 65. Some distribution programs have age cutoffs. The rules don't mention this but it's worth verifying whether any age validation logic is missing from the system.

**EC_006 – Concurrent distribution runs**
If two users trigger distribution at the same time for 10-Mar, Paul could potentially get distributed twice. The DB should have a unique constraint on (beneficiary_id, distribution_date) to prevent duplicates.

---

## Task 4 – Bugs and Issues in This Dataset

**Bug 1 – ID 102 (Mike) has a distribution date even though he's absent**
The dataset shows Distribution Date = 10-Mar for Mike, but he was absent. A distribution date should only be set after the distribution is confirmed to have occurred. Having a date there for an absent person implies the data was pre-populated incorrectly, or the system processed him and then marked him absent afterward. Either way, this is a data integrity issue.

**Bug 2 – ID 104 (Kate) has a distribution date despite being Inactive**
Same issue as Mike — Kate is Inactive but has a distribution date. This means either: (a) the date was set before her status changed to Inactive, or (b) the system isn't blocking Inactive users properly and assigned the date anyway. The DB should not have a distribution date for an Inactive beneficiary.

**Bug 3 – ID 105 (Jerry) has NULL Distribution Date**
A record reaching this stage (present and entitled) without a distribution date assigned suggests a workflow gap — either the scheduler didn't fire, or there's a bug in the date assignment logic. This record is stuck in an inconsistent state.

**Bug 4 – NULL Attendance stored in the DB (ID 106 Mark)**
Attendance should be an ENUM or constrained to a defined set of values (Present, Absent). Allowing NULL means any query filtering by `Attendance = 'Present'` would silently miss this record without error. A NOT NULL constraint with a default or a proper enum would prevent this.

**Bug 5 – Age of 12 for active beneficiary (ID 103 Karim)**
If the system is intended for adults or has a minimum age requirement, Karim being 12 and Active suggests the age validation either doesn't exist or wasn't enforced at the time of registration. This needs a business rules clarification but is worth flagging as a potential data quality issue.

---

## Task 5 – How to Validate This in UI + DB + API

### UI Layer Validation

- Navigate to the Distribution Management screen and filter by date = 10-Mar
- Verify that only Paul (ID 101) appears in the "Eligible for Distribution" list
- Verify that Mike (Absent), Kate (Inactive), Karim (No Entitlement), Jerry (No Date), and Mark (NULL Attendance) are either not shown or are shown with a clear ineligibility reason
- After triggering distribution, verify the UI shows "1 record distributed" or equivalent
- Check that the UI prevents re-processing the same date for already-distributed beneficiaries

### API Layer Validation

- `GET /api/beneficiaries?date=10-Mar&eligible=true` → response should contain only ID 101
- `POST /api/distribution` with payload for ID 102 → should return 400 with reason "Attendance: Absent"
- `POST /api/distribution` with payload for ID 104 → should return 400 with reason "Status: Inactive"
- `POST /api/distribution` with payload for ID 105 → should return 400 with reason "Distribution date is required"
- `POST /api/distribution` with payload for ID 106 → should return 400 with reason "Attendance not recorded"
- `POST /api/distribution` for ID 101 twice → second call should return 409 Conflict (duplicate distribution)

### DB Layer Validation

```sql
-- Confirm only Paul has a valid distribution record for 10-Mar
SELECT COUNT(*) FROM DistributionRecords
WHERE DistributionDate = '10-Mar'
AND Status = 'Processed';
-- Expected: 1

-- Check for data integrity issue: Inactive/Absent users should not have a processed distribution
SELECT b.ID, b.Name, b.Status, b.Attendance, d.DistributionDate
FROM Beneficiaries b
JOIN DistributionRecords d ON b.ID = d.BeneficiaryID
WHERE b.Status = 'Inactive' OR b.Attendance = 'Absent';
-- Expected: 0 rows

-- Flag records with NULL attendance
SELECT * FROM Beneficiaries WHERE Attendance IS NULL;
-- Expected: 0 rows (Mark's NULL attendance is a data quality issue to fix)

-- Verify no duplicate distributions per beneficiary per date
SELECT BeneficiaryID, DistributionDate, COUNT(*) AS cnt
FROM DistributionRecords
GROUP BY BeneficiaryID, DistributionDate
HAVING COUNT(*) > 1;
-- Expected: 0 rows
```
