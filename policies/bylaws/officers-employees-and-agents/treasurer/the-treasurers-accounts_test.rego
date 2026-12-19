# The examples of The Treasurer’s accounts, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-treasurers-accounts_test"]

import data.handbook.mlt.policies["the-treasurers-accounts"] as policy
import rego.v1

# Example: Full accounts, reported at the annual meeting
# They are full and accurate accounts of what came in and went out
# and the Treasurer reported on them at the annual meeting.
# The answer should be yes.

# METADATA
# title: "Full accounts, reported at the annual meeting"
# custom:
#   example:
#     id: "all-well"
#     title: "Full accounts, reported at the annual meeting"
#     facts: {"accounts-full": true, "reported-at-annual-meeting": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"accounts-full": true, "reported-at-annual-meeting": true}}
	answer.allow == true
}

# Example: Receipts in a shoebox
# They are not full and accurate and the Treasurer reported on them at the
# annual meeting.
# The answer should be no, because of (a).

# METADATA
# title: "Receipts in a shoebox"
# custom:
#   example:
#     id: "not-full"
#     title: "Receipts in a shoebox"
#     facts: {"accounts-full": false, "reported-at-annual-meeting": true}
#     expect: {allow: false, because: ["full"]}
test_not_full if {
	answer := policy.decision with input as {"facts": {"accounts-full": false, "reported-at-annual-meeting": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"full"}
}

# Example: No report at the annual meeting
# They are full and accurate accounts of what came in and went out
# and the Treasurer did not report at the annual meeting.
# The answer should be no, because of (b).

# METADATA
# title: "No report at the annual meeting"
# custom:
#   example:
#     id: "not-reported"
#     title: "No report at the annual meeting"
#     facts: {"accounts-full": true, "reported-at-annual-meeting": false}
#     expect: {allow: false, because: ["reported"]}
test_not_reported if {
	answer := policy.decision with input as {"facts": {"accounts-full": true, "reported-at-annual-meeting": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"reported"}
}
