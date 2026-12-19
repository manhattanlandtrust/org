# The examples of Opening a sub-account, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["opening-a-sub-account_test"]

import data.handbook.mlt.policies["opening-a-sub-account"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: MLT opens one in its name for a ready garden
# MLT has determined the garden is ready and it is in MLT’s name,
# for the garden’s charitable use.
# The answer should be yes.

# METADATA
# title: "MLT opens one in its name for a ready garden"
# custom:
#   example:
#     id: "all-well"
#     title: "MLT opens one in its name for a ready garden"
#     facts: {"found-ready": true, "in-mlts-name": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"found-ready": true, "in-mlts-name": true}}
	answer.allow == true
}

# Example: A new garden, not yet ready
# MLT has not determined the garden is ready and it is in MLT’s name,
# for the garden’s charitable use.
# The answer should be no, because of (a).

# METADATA
# title: "A new garden, not yet ready"
# custom:
#   example:
#     id: "not-ready"
#     title: "A new garden, not yet ready"
#     facts: {"found-ready": false, "in-mlts-name": true}
#     expect: {allow: false, because: ["ready"]}
test_not_ready if {
	answer := policy.decision with input as {"facts": {"found-ready": false, "in-mlts-name": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"ready"}
}

# Example: An account in the garden’s own name
# MLT has determined the garden is ready and it is in the garden’s own name.
# The answer should be no, because of (b).

# METADATA
# title: "An account in the garden’s own name"
# custom:
#   example:
#     id: "not-name"
#     title: "An account in the garden’s own name"
#     facts: {"found-ready": true, "in-mlts-name": false}
#     expect: {allow: false, because: ["name"]}
test_not_name if {
	answer := policy.decision with input as {"facts": {"found-ready": true, "in-mlts-name": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"name"}
}

# What it refuses in "A new garden, not yet ready",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_ready_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"found-ready": false,
		"in-mlts-name": true,
		"clause": "opening-a-sub-account",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "An account in the garden’s own name",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_name_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"found-ready": true,
		"in-mlts-name": false,
		"clause": "opening-a-sub-account",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
