# The examples of A garden MLT sponsors, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-sponsored-garden_test"]

import data.handbook.mlt.policies["a-sponsored-garden"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A volunteer garden group
# It is unincorporated and volunteers run it for the benefit of the
# local community.
# The answer should be yes.

# METADATA
# title: "A volunteer garden group"
# custom:
#   example:
#     id: "all-well"
#     title: "A volunteer garden group"
#     facts: {unincorporated: true, "volunteer-run": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"unincorporated": true, "volunteer-run": true}}
	answer.allow == true
}

# Example: A garden with its own nonprofit corporation
# It is incorporated and volunteers run it for the benefit of the
# local community.
# The answer should be no, because of (a).

# METADATA
# title: "A garden with its own nonprofit corporation"
# custom:
#   example:
#     id: "not-unincorporated"
#     title: "A garden with its own nonprofit corporation"
#     facts: {unincorporated: false, "volunteer-run": true}
#     expect: {allow: false, because: ["unincorporated"]}
test_not_unincorporated if {
	answer := policy.decision with input as {"facts": {"unincorporated": false, "volunteer-run": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"unincorporated"}
}

# Example: A garden run by a business
# It is unincorporated and it is not run by volunteers for the community.
# The answer should be no, because of (b).

# METADATA
# title: "A garden run by a business"
# custom:
#   example:
#     id: "not-volunteers"
#     title: "A garden run by a business"
#     facts: {unincorporated: true, "volunteer-run": false}
#     expect: {allow: false, because: ["volunteers"]}
test_not_volunteers if {
	answer := policy.decision with input as {"facts": {"unincorporated": true, "volunteer-run": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"volunteers"}
}

# What it refuses in "A garden with its own nonprofit corporation",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_unincorporated_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"unincorporated": false,
		"volunteer-run": true,
		"clause": "a-sponsored-garden",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A garden run by a business",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_volunteers_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"unincorporated": true,
		"volunteer-run": false,
		"clause": "a-sponsored-garden",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
