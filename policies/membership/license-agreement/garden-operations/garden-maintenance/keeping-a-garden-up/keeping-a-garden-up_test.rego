# The examples of Keeping a garden up, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["keeping-a-garden-up_test"]

import data.handbook.mlt.policies["keeping-a-garden-up"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.operations.policies.upkeep as standard
import rego.v1

# Example: Swept, watered, and the leaning fence reported
# The garden and its sidewalk are clean and safe, free of trash, debris,
# snow and ice, its trees, plants and beds are cared for,
# and MLT has been told of every major repair or hazard.
# The answer should be yes.

# METADATA
# title: "Swept, watered, and the leaning fence reported"
# custom:
#   example:
#     id: "all-well"
#     title: "Swept, watered, and the leaning fence reported"
#     facts:
#       "kept-clean": true
#       "plants-cared-for": true
#       "repairs-reported": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"kept-clean": true,
		"plants-cared-for": true,
		"repairs-reported": true,
	}}
	answer.allow == true
}

# Example: Snow left on the sidewalk
# The garden or its sidewalk is not clean and safe, its trees,
# plants and beds are cared for, and MLT has been told of every major repair
# or hazard.
# The answer should be no, because of (a).

# METADATA
# title: "Snow left on the sidewalk"
# custom:
#   example:
#     id: "not-clean"
#     title: "Snow left on the sidewalk"
#     facts:
#       "kept-clean": false
#       "plants-cared-for": true
#       "repairs-reported": true
#     expect: {allow: false, because: ["clean"]}
test_not_clean if {
	answer := policy.decision with input as {"facts": {
		"kept-clean": false,
		"plants-cared-for": true,
		"repairs-reported": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"clean"}
}

# Example: Beds left to weeds
# The garden and its sidewalk are clean and safe, free of trash, debris,
# snow and ice, its plants are neglected, and MLT has been told of every major
# repair or hazard.
# The answer should be no, because of (b).

# METADATA
# title: "Beds left to weeds"
# custom:
#   example:
#     id: "not-plants"
#     title: "Beds left to weeds"
#     facts:
#       "kept-clean": true
#       "plants-cared-for": false
#       "repairs-reported": true
#     expect: {allow: false, because: ["plants"]}
test_not_plants if {
	answer := policy.decision with input as {"facts": {
		"kept-clean": true,
		"plants-cared-for": false,
		"repairs-reported": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"plants"}
}

# Example: A dead tree nobody reported
# The garden and its sidewalk are clean and safe, free of trash, debris,
# snow and ice, its trees, plants and beds are cared for,
# and a major repair or hazard has not been reported.
# The answer should be no, because of (c).

# METADATA
# title: "A dead tree nobody reported"
# custom:
#   example:
#     id: "not-repairs"
#     title: "A dead tree nobody reported"
#     facts:
#       "kept-clean": true
#       "plants-cared-for": true
#       "repairs-reported": false
#     expect: {allow: false, because: ["repairs"]}
test_not_repairs if {
	answer := policy.decision with input as {"facts": {
		"kept-clean": true,
		"plants-cared-for": true,
		"repairs-reported": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"repairs"}
}

# What it allows in "Swept, watered, and the leaning fence reported",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"kept-clean": true,
		"plants-cared-for": true,
		"repairs-reported": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Snow left on the sidewalk",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_clean_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"kept-clean": false,
		"plants-cared-for": true,
		"repairs-reported": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Beds left to weeds", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_not_plants_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"kept-clean": true,
		"plants-cared-for": false,
		"repairs-reported": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A dead tree nobody reported",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_repairs_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"kept-clean": true,
		"plants-cared-for": true,
		"repairs-reported": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Snow left on the sidewalk",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_clean_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"kept-clean": false,
		"plants-cared-for": true,
		"repairs-reported": true,
		"clause": "operations.fairgarden.org/policies/upkeep",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Beds left to weeds", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_plants_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"kept-clean": true,
		"plants-cared-for": false,
		"repairs-reported": true,
		"clause": "operations.fairgarden.org/policies/upkeep",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A dead tree nobody reported",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_repairs_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"kept-clean": true,
		"plants-cared-for": true,
		"repairs-reported": false,
		"clause": "operations.fairgarden.org/policies/upkeep",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["keeping-a-garden-up"].decision`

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
