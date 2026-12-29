# Date range failures and reruns

The original APEX results are from upstream commit 1b16b55. The corrected SQL*Plus results are from Oracle 26ai Free.

| Case | Original expected result | Original outcome | Corrected outcome |
|---|---|---|---|
| M3-E02 | Both 9001 (1 Jan 00:00) and 9002 (31 Mar 12:00) | Only 9001 (Fail) | [9001 and 9002 · Pass](../member-3-query-handoff/03_Cross_Testing/Screenshots/M3-E02.png) |
| M3-E03 | Both 9001 (1 Nov 00:00) and 9002 (30 Nov 12:00) | Only 9001 (Fail) | [9001 and 9002 · Pass](../member-3-query-handoff/03_Cross_Testing/Screenshots/M3-E03.png) |
| M3-E04 | Both 9001 (1 Jan 00:00) and 9002 (31 Dec 12:00) | Only 9001 (Fail) | [9001 and 9002 · Pass](../member-3-query-handoff/03_Cross_Testing/Screenshots/M3-E04.png) |
