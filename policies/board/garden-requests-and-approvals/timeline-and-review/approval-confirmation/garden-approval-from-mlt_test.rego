# The examples of An approval from MLT, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-approval-from-mlt_test"]

import data.handbook.mlt.policies["garden-approval-from-mlt"] as policy
import data.org.fairgarden.finances.policies.approvals as standard
import rego.v1

# Example: Approved by email, and bought as asked
# MLT confirmed it in writing, by email or otherwise and its scope
# and cost are as approved.
# The answer should be yes.

# METADATA
# title: "Approved by email, and bought as asked"
# custom:
#   example:
#     id: "emailed"
#     title: "Approved by email, and bought as asked"
#     facts: {"confirmed-in-writing": true, "changed-since": false}
#     expect: {allow: true}
test_emailed if {
	answer := policy.decision with input as {"facts": {"confirmed-in-writing": true, "changed-since": false}}
	answer.allow == true
}

# Example: Said yes on the phone
# MLT has not confirmed it in writing and its scope and cost are as approved.
# The answer should be no, because of (a).

# METADATA
# title: "Said yes on the phone"
# custom:
#   example:
#     id: "on-the-phone"
#     title: "Said yes on the phone"
#     facts: {"confirmed-in-writing": false, "changed-since": false}
#     expect: {allow: false, because: ["in-writing"]}
test_on_the_phone if {
	answer := policy.decision with input as {"facts": {"confirmed-in-writing": false, "changed-since": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-writing"}
}

# Example: Approved at $500, and now costing $1,000
# MLT confirmed it in writing, by email or otherwise and its scope
# or cost has changed significantly since.
# The answer should be no, because of (b).

# METADATA
# title: "Approved at $500, and now costing $1,000"
# custom:
#   example:
#     id: "doubled"
#     title: "Approved at $500, and now costing $1,000"
#     facts: {"confirmed-in-writing": true, "changed-since": true}
#     expect: {allow: false, because: ["unchanged"]}
test_doubled if {
	answer := policy.decision with input as {"facts": {"confirmed-in-writing": true, "changed-since": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"unchanged"}
}

# What it refuses in "Said yes on the phone", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_on_the_phone_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"confirmed-in-writing": false,
		"changed-since": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Approved at $500, and now costing $1,000",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_doubled_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"confirmed-in-writing": true,
		"changed-since": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}
