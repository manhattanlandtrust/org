# The examples of Hearing a garden’s grievance, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["hearing-a-gardens-grievance_test"]

import data.handbook.mlt.policies["hearing-a-gardens-grievance"] as policy
import data.org.fairgarden.membership.policies.grievances as standard
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: Through the committee and the President,
# and six of ten vote to hear it
# It went first to the Garden Operations and Maintenance Committee,
# the committee’s chair told the President, the President could not resolve it,
# and brought it to the Board or the Members, the number voting to hear it is 6
# (60%), and the number of votes cast is 10.
# The answer should be yes.

# METADATA
# title: "Through the committee and the President, and six of ten vote to hear it"
# custom:
#   example:
#     id: "all-well"
#     title: "Through the committee and the President,
#       and six of ten vote to hear it"
#     facts:
#       "brought-to-committee": true
#       "president-told": true
#       "votes-to-hear": 6
#       "votes-cast": 10
#       "president-referred": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": true,
		"president-referred": true,
		"votes-to-hear": 6,
		"votes-cast": 10,
	}}
	answer.allow == true
}

# Example: Straight to the Board
# It skipped the committee, the committee’s chair told the President,
# the President could not resolve it, and brought it to the Board
# or the Members, the number voting to hear it is 6 (60%),
# and the number of votes cast is 10.
# The answer should be no, because of (a).

# METADATA
# title: "Straight to the Board"
# custom:
#   example:
#     id: "not-committee"
#     title: "Straight to the Board"
#     facts:
#       "brought-to-committee": false
#       "president-told": true
#       "votes-to-hear": 6
#       "votes-cast": 10
#       "president-referred": true
#     expect: {allow: false, because: ["committee"]}
test_not_committee if {
	answer := policy.decision with input as {"facts": {
		"brought-to-committee": false,
		"president-told": true,
		"president-referred": true,
		"votes-to-hear": 6,
		"votes-cast": 10,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"committee"}
}

# Example: The President never heard of it
# It went first to the Garden Operations and Maintenance Committee,
# the President was not told, the President could not resolve it,
# and brought it to the Board or the Members, the number voting to hear it is 6
# (60%), and the number of votes cast is 10.
# The answer should be no, because of (b).

# METADATA
# title: "The President never heard of it"
# custom:
#   example:
#     id: "not-president"
#     title: "The President never heard of it"
#     facts:
#       "brought-to-committee": true
#       "president-told": false
#       "votes-to-hear": 6
#       "votes-cast": 10
#       "president-referred": true
#     expect: {allow: false, because: ["president"]}
test_not_president if {
	answer := policy.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": false,
		"president-referred": true,
		"votes-to-hear": 6,
		"votes-cast": 10,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"president"}
}

# Example: The President is still working it out with the group
# It went first to the Garden Operations and Maintenance Committee,
# the committee’s chair told the President, the President has not brought it to
# the Board or the Members, the number voting to hear it is 6 (60%),
# and the number of votes cast is 10.
# The answer should be no, because of (c).

# METADATA
# title: "The President is still working it out with the group"
# custom:
#   example:
#     id: "not-referred"
#     title: "The President is still working it out with the group"
#     facts:
#       "brought-to-committee": true
#       "president-told": true
#       "president-referred": false
#       "votes-to-hear": 6
#       "votes-cast": 10
#     expect: {allow: false, because: ["referred"]}
test_not_referred if {
	answer := policy.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": true,
		"president-referred": false,
		"votes-to-hear": 6,
		"votes-cast": 10,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"referred"}
}

# Example: Five of ten vote to hear it
# It went first to the Garden Operations and Maintenance Committee,
# the committee’s chair told the President, the President could not resolve it,
# and brought it to the Board or the Members, the number voting to hear it is 5
# (50%), and the number of votes cast is 10.
# The answer should be no, because of (d).

# METADATA
# title: "Five of ten vote to hear it"
# custom:
#   example:
#     id: "not-majority"
#     title: "Five of ten vote to hear it"
#     facts:
#       "brought-to-committee": true
#       "president-told": true
#       "votes-to-hear": 5
#       "votes-cast": 10
#       "president-referred": true
#     expect: {allow: false, because: ["majority"]}
test_not_majority if {
	answer := policy.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": true,
		"president-referred": true,
		"votes-to-hear": 5,
		"votes-cast": 10,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# What it allows in "Through the committee and the President,
# and six of ten vote to hear it", nothing these documents follow refuses
# outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": true,
		"president-referred": true,
		"votes-to-hear": 6,
		"votes-cast": 10,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Straight to the Board", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_not_committee_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"brought-to-committee": false,
		"president-told": true,
		"president-referred": true,
		"votes-to-hear": 6,
		"votes-cast": 10,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The President never heard of it",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_president_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": false,
		"president-referred": true,
		"votes-to-hear": 6,
		"votes-cast": 10,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The President is still working it out with the group",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_referred_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": true,
		"president-referred": false,
		"votes-to-hear": 6,
		"votes-cast": 10,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Five of ten vote to hear it",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_majority_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": true,
		"president-referred": true,
		"votes-to-hear": 5,
		"votes-cast": 10,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Straight to the Board", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_committee_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"brought-to-committee": false,
		"president-told": true,
		"president-referred": true,
		"votes-to-hear": 6,
		"votes-cast": 10,
		"clause": "membership.fairgarden.org/policies/grievances",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The President never heard of it",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_president_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": false,
		"president-referred": true,
		"votes-to-hear": 6,
		"votes-cast": 10,
		"clause": "membership.fairgarden.org/policies/grievances",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The President is still working it out with the group",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_referred_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": true,
		"president-referred": false,
		"votes-to-hear": 6,
		"votes-cast": 10,
		"clause": "membership.fairgarden.org/policies/grievances",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Five of ten vote to hear it",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_majority_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"brought-to-committee": true,
		"president-told": true,
		"president-referred": true,
		"votes-to-hear": 5,
		"votes-cast": 10,
		"clause": "membership.fairgarden.org/policies/grievances",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["hearing-a-gardens-grievance"].decision`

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
