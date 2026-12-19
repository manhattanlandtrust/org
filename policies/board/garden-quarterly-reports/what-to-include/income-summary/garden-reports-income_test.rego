# The examples of A report’s income, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["garden-reports-income_test"]

import data.handbook.mlt.policies["garden-reports-income"] as policy
import rego.v1

# Example: Every source, with dates and check copies
# It lists every source of income, it gives totals and the dates received,
# and a scanned copy of every check is attached.
# The answer should be yes.

# METADATA
# title: "Every source, with dates and check copies"
# custom:
#   example:
#     id: "all-well"
#     title: "Every source, with dates and check copies"
#     facts:
#       "all-sources": true
#       "totals-and-dates": true
#       "check-copies": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"all-sources": true,
		"totals-and-dates": true,
		"check-copies": true,
	}}
	answer.allow == true
}

# Example: The donation box left out
# A source is missing, it gives totals and the dates received,
# and a scanned copy of every check is attached.
# The answer should be no, because of (a).

# METADATA
# title: "The donation box left out"
# custom:
#   example:
#     id: "not-all-sources"
#     title: "The donation box left out"
#     facts:
#       "all-sources": false
#       "totals-and-dates": true
#       "check-copies": true
#     expect: {allow: false, because: ["all-sources"]}
test_not_all_sources if {
	answer := policy.decision with input as {"facts": {
		"all-sources": false,
		"totals-and-dates": true,
		"check-copies": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"all-sources"}
}

# Example: No dates
# It lists every source of income, totals or dates are missing,
# and a scanned copy of every check is attached.
# The answer should be no, because of (b).

# METADATA
# title: "No dates"
# custom:
#   example:
#     id: "not-totals-and-dates"
#     title: "No dates"
#     facts:
#       "all-sources": true
#       "totals-and-dates": false
#       "check-copies": true
#     expect: {allow: false, because: ["totals-and-dates"]}
test_not_totals_and_dates if {
	answer := policy.decision with input as {"facts": {
		"all-sources": true,
		"totals-and-dates": false,
		"check-copies": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"totals-and-dates"}
}

# Example: No check copies
# It lists every source of income, it gives totals and the dates received,
# and check copies are missing.
# The answer should be no, because of (c).

# METADATA
# title: "No check copies"
# custom:
#   example:
#     id: "not-check-copies"
#     title: "No check copies"
#     facts:
#       "all-sources": true
#       "totals-and-dates": true
#       "check-copies": false
#     expect: {allow: false, because: ["check-copies"]}
test_not_check_copies if {
	answer := policy.decision with input as {"facts": {
		"all-sources": true,
		"totals-and-dates": true,
		"check-copies": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"check-copies"}
}
