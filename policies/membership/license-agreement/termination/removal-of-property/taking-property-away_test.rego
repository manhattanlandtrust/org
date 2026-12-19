# The examples of Taking property away, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["taking-property-away_test"]

import data.handbook.mlt.policies["taking-property-away"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A member’s own folding chairs
# It is the group’s own personal property and it is neither planted nor donated.
# The answer should be yes.

# METADATA
# title: "A member’s own folding chairs"
# custom:
#   example:
#     id: "all-well"
#     title: "A member’s own folding chairs"
#     facts: {"personal-property": true, "planted-or-donated": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"personal-property": true, "planted-or-donated": false}}
	answer.allow == true
}

# Example: MLT’s hose
# It is not the group’s personal property and it is neither planted nor donated.
# The answer should be no, because of (a).

# METADATA
# title: "MLT’s hose"
# custom:
#   example:
#     id: "not-personal"
#     title: "MLT’s hose"
#     facts: {"personal-property": false, "planted-or-donated": false}
#     expect: {allow: false, because: ["personal"]}
test_not_personal if {
	answer := policy.decision with input as {"facts": {"personal-property": false, "planted-or-donated": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"personal"}
}

# Example: A donated bench
# It is the group’s own personal property and it is a plant, tree or shrub,
# or an improvement donated to the Garden.
# The answer should be no, because of (b).

# METADATA
# title: "A donated bench"
# custom:
#   example:
#     id: "not-stays"
#     title: "A donated bench"
#     facts: {"personal-property": true, "planted-or-donated": true}
#     expect: {allow: false, because: ["stays"]}
test_not_stays if {
	answer := policy.decision with input as {"facts": {"personal-property": true, "planted-or-donated": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"stays"}
}

# What it refuses in "MLT’s hose", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_personal_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"personal-property": false,
		"planted-or-donated": false,
		"clause": "taking-property-away",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A donated bench", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_stays_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"personal-property": true,
		"planted-or-donated": true,
		"clause": "taking-property-away",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
