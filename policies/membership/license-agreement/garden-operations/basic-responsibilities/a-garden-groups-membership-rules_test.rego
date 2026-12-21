# The examples of A garden group’s rules for joining, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-garden-groups-membership-rules_test"]

import data.handbook.mlt.policies["a-garden-groups-membership-rules"] as policy
import data.org.fairgarden.growth.policies["membership-rules"] as standard
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: Written rules that welcome anyone who will do their share
# The rules let anyone apply, wherever they live,
# the rules say what members are responsible for,
# and how new members are accepted, and the rules treat nobody differently for
# who they are.
# The answer should be yes.

# METADATA
# title: "Written rules that welcome anyone who will do their share"
# custom:
#   example:
#     id: "open"
#     title: "Written rules that welcome anyone who will do their share"
#     facts:
#       "restricted-by-residency": false
#       "criteria-written": true
#       discriminates: false
#     expect: {allow: true}
test_open if {
	answer := policy.decision with input as {"facts": {
		"restricted-by-residency": false,
		"criteria-written": true,
		"discriminates": false,
	}}
	answer.allow == true
}

# Example: Rules that take only people from the block
# The rules keep out people who live elsewhere, the rules say what members are
# responsible for, and how new members are accepted,
# and the rules treat nobody differently for who they are.
# The answer should be no, because of (a).

# METADATA
# title: "Rules that take only people from the block"
# custom:
#   example:
#     id: "block-only"
#     title: "Rules that take only people from the block"
#     facts:
#       "restricted-by-residency": true
#       "criteria-written": true
#       discriminates: false
#     expect: {allow: false, because: ["open-to-all"]}
test_block_only if {
	answer := policy.decision with input as {"facts": {
		"restricted-by-residency": true,
		"criteria-written": true,
		"discriminates": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"open-to-all"}
}

# Example: Nothing written down: whoever the chair likes
# The rules let anyone apply, wherever they live,
# the rules do not say what members are responsible for,
# or how new members are accepted, and the rules treat nobody differently for
# who they are.
# The answer should be no, because of (b).

# METADATA
# title: "Nothing written down: whoever the chair likes"
# custom:
#   example:
#     id: "unwritten"
#     title: "Nothing written down: whoever the chair likes"
#     facts:
#       "restricted-by-residency": false
#       "criteria-written": false
#       discriminates: false
#     expect: {allow: false, because: ["written"]}
test_unwritten if {
	answer := policy.decision with input as {"facts": {
		"restricted-by-residency": false,
		"criteria-written": false,
		"discriminates": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"written"}
}

# What it allows in "Written rules that welcome anyone who will do their share",
# nothing these documents follow refuses outright in the standard it answers.
test_open_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"restricted-by-residency": false,
		"criteria-written": true,
		"discriminates": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Rules that take only people from the block",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_block_only_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"restricted-by-residency": true,
		"criteria-written": true,
		"discriminates": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Nothing written down: whoever the chair likes",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_unwritten_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"restricted-by-residency": false,
		"criteria-written": false,
		"discriminates": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Rules that take only people from the block",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_block_only_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"restricted-by-residency": true,
		"criteria-written": true,
		"discriminates": false,
		"clause": "growth.fairgarden.org/policies/membership-rules",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Nothing written down: whoever the chair likes",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_unwritten_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"restricted-by-residency": false,
		"criteria-written": false,
		"discriminates": false,
		"clause": "growth.fairgarden.org/policies/membership-rules",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["a-garden-groups-membership-rules"].decision`

# Whether an answer beneath this one, of an organization these documents follow,
# refuses outright: for what it was told, and not for what it was not.
refused_beneath(answer) if {
	some mine in answer.by
	mine.by == own
	some other in answer.by
	other.layer < mine.layer
	other.decision.allow == false
	not lacking(other)
}

# Whether an answer wants facts it was not told.
lacking(other) if count(other.decision.missing) > 0
