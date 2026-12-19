# The examples of Recording petty cash, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["recording-petty-cash_test"]

import data.handbook.mlt.policies["recording-petty-cash"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Logged, and in the summary
# Every transaction is logged, the garden has a sub-account,
# and its transactions are in the quarterly summaries.
# The answer should be yes.

# METADATA
# title: "Logged, and in the summary"
# custom:
#   example:
#     id: "all-well"
#     title: "Logged, and in the summary"
#     facts:
#       logged: true
#       "under-option-a": true
#       "in-quarterly-summary": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"logged": true,
		"under-option-a": true,
		"in-quarterly-summary": true,
	}}
	answer.allow == true
}

# Example: Cash spent with no record
# Some transactions are not logged, the garden has a sub-account,
# and its transactions are in the quarterly summaries.
# The answer should be no, because of (a).

# METADATA
# title: "Cash spent with no record"
# custom:
#   example:
#     id: "not-logged"
#     title: "Cash spent with no record"
#     facts:
#       logged: false
#       "under-option-a": true
#       "in-quarterly-summary": true
#     expect: {allow: false, because: ["logged"]}
test_not_logged if {
	answer := policy.decision with input as {"facts": {
		"logged": false,
		"under-option-a": true,
		"in-quarterly-summary": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"logged"}
}

# Example: Left out of the summary
# Every transaction is logged, the garden has a sub-account,
# and its transactions are left out of the quarterly summaries.
# The answer should be no, because of (b).

# METADATA
# title: "Left out of the summary"
# custom:
#   example:
#     id: "not-reported"
#     title: "Left out of the summary"
#     facts:
#       logged: true
#       "under-option-a": true
#       "in-quarterly-summary": false
#     expect: {allow: false, because: ["reported"]}
test_not_reported if {
	answer := policy.decision with input as {"facts": {
		"logged": true,
		"under-option-a": true,
		"in-quarterly-summary": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"reported"}
}

# What it refuses in "Cash spent with no record",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_logged_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"logged": false,
		"under-option-a": true,
		"in-quarterly-summary": true,
		"clause": "recording-petty-cash",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Left out of the summary", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_reported_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"logged": true,
		"under-option-a": true,
		"in-quarterly-summary": false,
		"clause": "recording-petty-cash",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
