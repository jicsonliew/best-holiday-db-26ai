# Best Holiday Local — demo dataset BH26-DEMO-01

Imported to BH26_COURSEWORK in FREEPDB1 using one Oracle transaction. The original 112 rows were compared before and after the import. No existing rows changed. The original seed and the cross-test results are preserved in the member folders.

| Table | Before | Added | After |
|---|---:|---:|---:|
| AGENT | 3 | 2 | 5 |
| AUDIT_LOG | 2 | 46 | 48 |
| BOOKING | 11 | 28 | 39 |
| BOOKING_PASSENGER | 13 | 60 | 73 |
| CANCELLATION | 1 | 4 | 5 |
| CANCELLATION_POLICY | 4 | 0 | 4 |
| CUSTOMER | 10 | 62 | 72 |
| DEPARTMENT | 4 | 0 | 4 |
| DEPARTURE | 6 | 5 | 11 |
| FLIGHT | 12 | 10 | 22 |
| INSTALMENT_PLAN | 1 | 5 | 6 |
| INSURANCE | 5 | 51 | 56 |
| INSURANCE_FAMILY_MEMBER | 2 | 7 | 9 |
| INVOICE | 6 | 22 | 28 |
| PAYMENT | 13 | 45 | 58 |
| REFUND | 1 | 4 | 5 |
| ROOM_TYPE | 4 | 0 | 4 |
| STAFF | 6 | 0 | 6 |
| STAFF_ROLE | 3 | 0 | 3 |
| TOUR_PACKAGE | 5 | 5 | 10 |
| **Total** | **112** | **356** | **468** |

## Demo results on the expanded copy

- 39 bookings: 23 confirmed, five completed, six pending and five cancelled.
- 73 passenger rows include cancelled bookings. The seat report excludes cancellations.
- Four new cancellations exercise the 10%, 30%, 50% and 90% tiers using confirmed deposits. Four new refund letters total MYR 2,650.
- Hokkaido Summer 8D has 16 active passengers and an assigned leader.
- Gross confirmed receipts lead with Hokkaido Summer 8D at MYR 42,603.34, before refunds.
- The mean departure price is MYR 4,143.45. Japan Sakura, Hokkaido, Melbourne and Korea are above that average.

The added names, passport codes, contact numbers and transactions are fictional. The planned trips and payment scenarios use 29 December 2026 as their reference date. Use the original 113-row seed for the submitted cross-tests.
