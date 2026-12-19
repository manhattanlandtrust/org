# The examples of Reporting well, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["garden-reporting-well_test"]

import data.handbook.mlt.policies["garden-reporting-well"] as policy
import rego.v1

# Example: Daily records, receipts backed up, reconciled
# Income and expenses are recorded as they occur,
# records are reconciled with the ledgers and what MLT sees,
# and unusual transactions are explained in the report.
# The answer should be yes.

# METADATA
# title: "Daily records, receipts backed up, reconciled"
# custom:
#   example:
#     id: "all-well"
#     title: "Daily records, receipts backed up, reconciled"
#     facts:
#       "daily-records": true
#       reconciled: true
#       "discrepancies-noted": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"daily-records": true,
		"reconciled": true,
		"discrepancies-noted": true,
	}}
	answer.allow == true
}

# Example: Written up at quarter’s end
# They are written up later from memory, records are reconciled with the ledgers
# and what MLT sees, and unusual transactions are explained in the report.
# The answer should be no, because of (a).

# METADATA
# title: "Written up at quarter’s end"
# custom:
#   example:
#     id: "not-daily-records"
#     title: "Written up at quarter’s end"
#     facts:
#       "daily-records": false
#       reconciled: true
#       "discrepancies-noted": true
#     expect: {allow: false, because: ["daily-records"]}
test_not_daily_records if {
	answer := policy.decision with input as {"facts": {
		"daily-records": false,
		"reconciled": true,
		"discrepancies-noted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"daily-records"}
}

# Example: The ledger and bank differ
# Income and expenses are recorded as they occur, they do not match,
# and unusual transactions are explained in the report.
# The answer should be no, because of (b).

# METADATA
# title: "The ledger and bank differ"
# custom:
#   example:
#     id: "not-reconciled"
#     title: "The ledger and bank differ"
#     facts:
#       "daily-records": true
#       reconciled: false
#       "discrepancies-noted": true
#     expect: {allow: false, because: ["reconciled"]}
test_not_reconciled if {
	answer := policy.decision with input as {"facts": {
		"daily-records": true,
		"reconciled": false,
		"discrepancies-noted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"reconciled"}
}

# Example: A refund unexplained
# Income and expenses are recorded as they occur,
# records are reconciled with the ledgers and what MLT sees,
# and an unusual one is unexplained.
# The answer should be no, because of (c).

# METADATA
# title: "A refund unexplained"
# custom:
#   example:
#     id: "not-discrepancies-noted"
#     title: "A refund unexplained"
#     facts:
#       "daily-records": true
#       reconciled: true
#       "discrepancies-noted": false
#     expect: {allow: false, because: ["discrepancies-noted"]}
test_not_discrepancies_noted if {
	answer := policy.decision with input as {"facts": {
		"daily-records": true,
		"reconciled": true,
		"discrepancies-noted": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"discrepancies-noted"}
}
