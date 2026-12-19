# The examples of Changing the license, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["changing-the-license_test"]

import data.handbook.mlt.policies["changing-the-license"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A written change both signed
# It is in writing and MLT and the garden group both signed it.
# The answer should be yes.

# METADATA
# title: "A written change both signed"
# custom:
#   example:
#     id: "all-well"
#     title: "A written change both signed"
#     facts: {"in-writing": true, "signed-by-both": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"in-writing": true, "signed-by-both": true}}
	answer.allow == true
}

# Example: Agreed by phone
# It is not in writing and not both signed it.
# The answer should be no, because of (a).

# METADATA
# title: "Agreed by phone"
# custom:
#   example:
#     id: "not-written"
#     title: "Agreed by phone"
#     facts: {"in-writing": false, "signed-by-both": false}
#     expect: {allow: false, because: ["written"]}
test_not_written if {
	answer := policy.decision with input as {"facts": {"in-writing": false, "signed-by-both": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"written"}
}

# Example: Signed by MLT only
# It is in writing and not both signed it.
# The answer should be no, because of (b).

# METADATA
# title: "Signed by MLT only"
# custom:
#   example:
#     id: "not-signed"
#     title: "Signed by MLT only"
#     facts: {"in-writing": true, "signed-by-both": false}
#     expect: {allow: false, because: ["signed"]}
test_not_signed if {
	answer := policy.decision with input as {"facts": {"in-writing": true, "signed-by-both": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"signed"}
}

# What it refuses in "Agreed by phone", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_written_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"in-writing": false,
		"signed-by-both": false,
		"clause": "changing-the-license",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Signed by MLT only", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_signed_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"in-writing": true,
		"signed-by-both": false,
		"clause": "changing-the-license",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
