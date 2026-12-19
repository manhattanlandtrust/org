# The examples of The petty cash custodian, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-petty-cash-custodian_test"]

import data.handbook.mlt.policies["garden-petty-cash-custodian"] as policy
import data.org.fairgarden.finances.policies["petty-cash-ledger"] as standard
import rego.v1

# Example: The Treasurer keeps it, reconciled last month
# The garden has recorded its custodian, usually its Treasurer
# and the time since the ledger was last reconciled with the cash is 30 days.
# The answer should be yes.

# METADATA
# title: "The Treasurer keeps it, reconciled last month"
# custom:
#   example:
#     id: "kept"
#     title: "The Treasurer keeps it, reconciled last month"
#     facts: {"custodian-recorded": true, "days-since-reconciled": 30}
#     expect: {allow: true}
test_kept if {
	answer := policy.decision with input as {"facts": {"custodian-recorded": true, "days-since-reconciled": 30}}
	answer.allow == true
}

# Example: Kept in the shed, nobody’s in particular
# The garden has recorded no custodian and the time since the ledger was last
# reconciled with the cash is 30 days.
# The answer should be no, because of (a).

# METADATA
# title: "Kept in the shed, nobody’s in particular"
# custom:
#   example:
#     id: "nobody"
#     title: "Kept in the shed, nobody’s in particular"
#     facts: {"custodian-recorded": false, "days-since-reconciled": 30}
#     expect: {allow: false, because: ["custodian"]}
test_nobody if {
	answer := policy.decision with input as {"facts": {"custodian-recorded": false, "days-since-reconciled": 30}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"custodian"}
}

# Example: Not reconciled since last year
# The garden has recorded its custodian, usually its Treasurer
# and the time since the ledger was last reconciled with the cash is 200 days.
# The answer should be no, because of (b).

# METADATA
# title: "Not reconciled since last year"
# custom:
#   example:
#     id: "stale"
#     title: "Not reconciled since last year"
#     facts: {"custodian-recorded": true, "days-since-reconciled": 200}
#     expect: {allow: false, because: ["reconciled"]}
test_stale if {
	answer := policy.decision with input as {"facts": {"custodian-recorded": true, "days-since-reconciled": 200}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"reconciled"}
}

# What it refuses in "Kept in the shed, nobody’s in particular",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_nobody_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"custodian-recorded": false,
		"days-since-reconciled": 30,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Not reconciled since last year",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_stale_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"custodian-recorded": true,
		"days-since-reconciled": 200,
	}}]
	every answer in answers {
		answer.allow == false
	}
}
