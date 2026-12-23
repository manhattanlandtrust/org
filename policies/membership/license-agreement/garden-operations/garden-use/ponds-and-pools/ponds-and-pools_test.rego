# The examples of Ponds and pools, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["ponds-and-pools_test"]

import data.handbook.mlt.policies["ponds-and-pools"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A wading pool, clean, with a gardener beside it
# It is properly maintained and its use is supervised.
# The answer should be yes.

# METADATA
# title: "A wading pool, clean, with a gardener beside it"
# custom:
#   example:
#     id: "all-well"
#     title: "A wading pool, clean, with a gardener beside it"
#     facts: {"kept-up": true, supervised: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"kept-up": true, "supervised": true}}
	answer.allow == true
}

# Example: Green water in the pond
# It is not maintained and its use is supervised.
# The answer should be no, because of (a).

# METADATA
# title: "Green water in the pond"
# custom:
#   example:
#     id: "not-kept-up"
#     title: "Green water in the pond"
#     facts: {"kept-up": false, supervised: true}
#     expect: {allow: false, because: ["kept-up"]}
test_not_kept_up if {
	answer := policy.decision with input as {"facts": {"kept-up": false, "supervised": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kept-up"}
}

# Example: Children in the pool, and no adult there
# It is properly maintained and nobody supervises its use.
# The answer should be no, because of (b).

# METADATA
# title: "Children in the pool, and no adult there"
# custom:
#   example:
#     id: "not-supervised"
#     title: "Children in the pool, and no adult there"
#     facts: {"kept-up": true, supervised: false}
#     expect: {allow: false, because: ["supervised"]}
test_not_supervised if {
	answer := policy.decision with input as {"facts": {"kept-up": true, "supervised": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"supervised"}
}

# What it refuses in "Green water in the pond", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_kept_up_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"kept-up": false,
		"supervised": true,
		"clause": "ponds-and-pools",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Children in the pool, and no adult there",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_supervised_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"kept-up": true,
		"supervised": false,
		"clause": "ponds-and-pools",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
