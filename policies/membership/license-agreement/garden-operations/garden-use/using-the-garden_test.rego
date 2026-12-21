# The examples of Using the garden, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["using-the-garden_test"]

import data.handbook.mlt.policies["using-the-garden"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.operations.policies["space-use"] as standard
import rego.v1

# Example: A work day weeding the beds
# It is for no one’s own gain or convenience, no alcohol is drunk, made or sold,
# and it is neither illegal nor a nuisance.
# The answer should be yes.

# METADATA
# title: "A work day weeding the beds"
# custom:
#   example:
#     id: "workday"
#     title: "A work day weeding the beds"
#     facts:
#       "for-private-gain": false
#       alcohol: false
#       "illegal-or-nuisance": false
#     expect: {allow: true}
test_workday if {
	answer := policy.decision with input as {"facts": {
		"for-private-gain": false,
		"alcohol": false,
		"illegal-or-nuisance": false,
	}}
	answer.allow == true
}

# Example: A neighbor parks a scooter there
# It is for someone’s own gain or convenience: parking a vehicle,
# storing furniture or goods, selling for their own profit,
# keeping animals that live there, or living there, no alcohol is drunk,
# made or sold, and it is neither illegal nor a nuisance.
# The answer should be no, because of (a).

# METADATA
# title: "A neighbor parks a scooter there"
# custom:
#   example:
#     id: "parking"
#     title: "A neighbor parks a scooter there"
#     facts:
#       "for-private-gain": true
#       alcohol: false
#       "illegal-or-nuisance": false
#     expect: {allow: false, because: ["public"]}
test_parking if {
	answer := policy.decision with input as {"facts": {
		"for-private-gain": true,
		"alcohol": false,
		"illegal-or-nuisance": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"public"}
}

# Example: A harvest party with beer
# It is for no one’s own gain or convenience, alcohol is drunk, made or sold,
# and it is neither illegal nor a nuisance.
# The answer should be no, because of (b).

# METADATA
# title: "A harvest party with beer"
# custom:
#   example:
#     id: "beer"
#     title: "A harvest party with beer"
#     facts:
#       "for-private-gain": false
#       alcohol: true
#       "illegal-or-nuisance": false
#     expect: {allow: false, because: ["no-alcohol"]}
test_beer if {
	answer := policy.decision with input as {"facts": {
		"for-private-gain": false,
		"alcohol": true,
		"illegal-or-nuisance": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-alcohol"}
}

# What it allows in "A work day weeding the beds",
# nothing these documents follow refuses outright in the standard it answers.
test_workday_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"for-private-gain": false,
		"alcohol": false,
		"illegal-or-nuisance": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A neighbor parks a scooter there",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_parking_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"for-private-gain": true,
		"alcohol": false,
		"illegal-or-nuisance": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A harvest party with beer",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_beer_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"for-private-gain": false,
		"alcohol": true,
		"illegal-or-nuisance": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A neighbor parks a scooter there",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_parking_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"for-private-gain": true,
		"alcohol": false,
		"illegal-or-nuisance": false,
		"clause": "operations.fairgarden.org/policies/space-use",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A harvest party with beer",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_beer_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"for-private-gain": false,
		"alcohol": true,
		"illegal-or-nuisance": false,
		"clause": "operations.fairgarden.org/policies/space-use",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["using-the-garden"].decision`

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
