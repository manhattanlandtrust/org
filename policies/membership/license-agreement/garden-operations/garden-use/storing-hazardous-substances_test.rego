# The examples of Storing hazardous substances, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["storing-hazardous-substances_test"]

import data.handbook.mlt.policies["storing-hazardous-substances"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.operations.policies["hazardous-storage"] as standard
import rego.v1

# Example: A bin of compost
# It is not hazardous, it is not a small amount of fuel for a barbecue
# or garden tool, it is not a potentially harmful liquid or chemical,
# and it is not locked away from children.
# The answer should be yes.

# METADATA
# title: "A bin of compost"
# custom:
#   example:
#     id: "compost"
#     title: "A bin of compost"
#     facts:
#       hazardous: false
#       "small-fuel": false
#       "garden-chemical": false
#       "locked-away": false
#     expect: {allow: true}
test_compost if {
	answer := policy.decision with input as {"facts": {
		"hazardous": false,
		"small-fuel": false,
		"garden-chemical": false,
		"locked-away": false,
	}}
	answer.allow == true
}

# Example: A two-gallon can of mower fuel in the locked shed
# It could harm people or the environment if handled,
# stored or thrown away badly, it is five gallons or less of fuel for a barbecue
# or a motorized garden tool, it is not a potentially harmful liquid
# or chemical, and it is locked away, out of children’s reach.
# The answer should be yes.

# METADATA
# title: "A two-gallon can of mower fuel in the locked shed"
# custom:
#   example:
#     id: "mower-fuel"
#     title: "A two-gallon can of mower fuel in the locked shed"
#     facts:
#       hazardous: true
#       "small-fuel": true
#       "garden-chemical": false
#       "locked-away": true
#     expect: {allow: true}
test_mower_fuel if {
	answer := policy.decision with input as {"facts": {
		"hazardous": true,
		"small-fuel": true,
		"garden-chemical": false,
		"locked-away": true,
	}}
	answer.allow == true
}

# Example: The same can left by the beds
# It could harm people or the environment if handled,
# stored or thrown away badly, it is five gallons or less of fuel for a barbecue
# or a motorized garden tool, it is not a potentially harmful liquid
# or chemical, and it is not locked away from children.
# The answer should be no, because of (b).

# METADATA
# title: "The same can left by the beds"
# custom:
#   example:
#     id: "fuel-out"
#     title: "The same can left by the beds"
#     facts:
#       hazardous: true
#       "small-fuel": true
#       "garden-chemical": false
#       "locked-away": false
#     expect: {allow: false, because: ["locked"]}
test_fuel_out if {
	answer := policy.decision with input as {"facts": {
		"hazardous": true,
		"small-fuel": true,
		"garden-chemical": false,
		"locked-away": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"locked"}
}

# Example: A pile of asbestos siding from the old shed
# It could harm people or the environment if handled,
# stored or thrown away badly, it is not a small amount of fuel for a barbecue
# or garden tool, it is not a potentially harmful liquid or chemical,
# and it is locked away, out of children’s reach.
# The answer should be no, because of (a).

# METADATA
# title: "A pile of asbestos siding from the old shed"
# custom:
#   example:
#     id: "asbestos"
#     title: "A pile of asbestos siding from the old shed"
#     facts:
#       hazardous: true
#       "small-fuel": false
#       "garden-chemical": false
#       "locked-away": true
#     expect: {allow: false, because: ["not-hazardous"]}
test_asbestos if {
	answer := policy.decision with input as {"facts": {
		"hazardous": true,
		"small-fuel": false,
		"garden-chemical": false,
		"locked-away": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-hazardous"}
}

# What it allows in "A bin of compost", nothing these documents follow refuses
# outright in the standard it answers.
test_compost_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"hazardous": false,
		"small-fuel": false,
		"garden-chemical": false,
		"locked-away": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A two-gallon can of mower fuel in the locked shed",
# nothing these documents follow refuses outright in the standard it answers.
test_mower_fuel_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"hazardous": true,
		"small-fuel": true,
		"garden-chemical": false,
		"locked-away": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "The same can left by the beds",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_fuel_out_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"hazardous": true,
		"small-fuel": true,
		"garden-chemical": false,
		"locked-away": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A pile of asbestos siding from the old shed",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_asbestos_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"hazardous": true,
		"small-fuel": false,
		"garden-chemical": false,
		"locked-away": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The same can left by the beds",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_fuel_out_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"hazardous": true,
		"small-fuel": true,
		"garden-chemical": false,
		"locked-away": false,
		"clause": "operations.fairgarden.org/policies/hazardous-storage",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A pile of asbestos siding from the old shed",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_asbestos_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"hazardous": true,
		"small-fuel": false,
		"garden-chemical": false,
		"locked-away": true,
		"clause": "operations.fairgarden.org/policies/hazardous-storage",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["storing-hazardous-substances"].decision`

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
