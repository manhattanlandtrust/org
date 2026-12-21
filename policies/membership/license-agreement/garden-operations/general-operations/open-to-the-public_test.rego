# The examples of Open to the public, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["open-to-the-public_test"]

import data.handbook.mlt.policies["open-to-the-public"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.operations.policies["public-hours"] as standard
import rego.v1

# Example: Open 12 hours a week in June, with the hours on the gate
# The time the garden is open to the public each week is 12 hours,
# it is between April and October, the garden is not closed for bad weather,
# and the open hours, and a contact’s name and phone number,
# are posted where people passing on the sidewalk can read them.
# The answer should be yes.

# METADATA
# title: "Open 12 hours a week in June, with the hours on the gate"
# custom:
#   example:
#     id: "summer"
#     title: "Open 12 hours a week in June, with the hours on the gate"
#     facts:
#       "weekly-open-hours": 12
#       "in-season": true
#       "bad-weather": false
#       "hours-posted": true
#     expect: {allow: true}
test_summer if {
	answer := policy.decision with input as {"facts": {
		"weekly-open-hours": 12,
		"in-season": true,
		"bad-weather": false,
		"hours-posted": true,
	}}
	answer.allow == true
}

# Example: Open 6 hours a week in July
# The time the garden is open to the public each week is 6 hours,
# it is between April and October, the garden is not closed for bad weather,
# and the open hours, and a contact’s name and phone number,
# are posted where people passing on the sidewalk can read them.
# The answer should be no, because of (a).

# METADATA
# title: "Open 6 hours a week in July"
# custom:
#   example:
#     id: "summer-short"
#     title: "Open 6 hours a week in July"
#     facts:
#       "weekly-open-hours": 6
#       "in-season": true
#       "bad-weather": false
#       "hours-posted": true
#     expect: {allow: false, because: ["ten-hours"]}
test_summer_short if {
	answer := policy.decision with input as {"facts": {
		"weekly-open-hours": 6,
		"in-season": true,
		"bad-weather": false,
		"hours-posted": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"ten-hours"}
}

# Example: Open 2 hours a week in January
# The time the garden is open to the public each week is 2 hours,
# it is between November and March, the garden is not closed for bad weather,
# and the open hours, and a contact’s name and phone number,
# are posted where people passing on the sidewalk can read them.
# The answer should be yes.

# METADATA
# title: "Open 2 hours a week in January"
# custom:
#   example:
#     id: "winter"
#     title: "Open 2 hours a week in January"
#     facts:
#       "weekly-open-hours": 2
#       "in-season": false
#       "bad-weather": false
#       "hours-posted": true
#     expect: {allow: true}
test_winter if {
	answer := policy.decision with input as {"facts": {
		"weekly-open-hours": 2,
		"in-season": false,
		"bad-weather": false,
		"hours-posted": true,
	}}
	answer.allow == true
}

# Example: Closed for a week of storms in October
# The time the garden is open to the public each week is 0 hours,
# it is between April and October, the garden is closed for bad weather,
# and the open hours, and a contact’s name and phone number,
# are posted where people passing on the sidewalk can read them.
# The answer should be yes.

# METADATA
# title: "Closed for a week of storms in October"
# custom:
#   example:
#     id: "storm"
#     title: "Closed for a week of storms in October"
#     facts:
#       "weekly-open-hours": 0
#       "in-season": true
#       "bad-weather": true
#       "hours-posted": true
#     expect: {allow: true}
test_storm if {
	answer := policy.decision with input as {"facts": {
		"weekly-open-hours": 0,
		"in-season": true,
		"bad-weather": true,
		"hours-posted": true,
	}}
	answer.allow == true
}

# Example: Open 14 hours, with nothing posted
# The time the garden is open to the public each week is 14 hours,
# it is between April and October, the garden is not closed for bad weather,
# and the open hours and a contact are not posted
# where passers-by can read them.
# The answer should be no, because of (b).

# METADATA
# title: "Open 14 hours, with nothing posted"
# custom:
#   example:
#     id: "no-sign"
#     title: "Open 14 hours, with nothing posted"
#     facts:
#       "weekly-open-hours": 14
#       "in-season": true
#       "bad-weather": false
#       "hours-posted": false
#     expect: {allow: false, because: ["posted"]}
test_no_sign if {
	answer := policy.decision with input as {"facts": {
		"weekly-open-hours": 14,
		"in-season": true,
		"bad-weather": false,
		"hours-posted": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"posted"}
}

# What it allows in "Open 12 hours a week in June, with the hours on the gate",
# nothing these documents follow refuses outright in the standard it answers.
test_summer_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"weekly-open-hours": 12,
		"in-season": true,
		"bad-weather": false,
		"hours-posted": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Open 2 hours a week in January",
# nothing these documents follow refuses outright in the standard it answers.
test_winter_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"weekly-open-hours": 2,
		"in-season": false,
		"bad-weather": false,
		"hours-posted": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Closed for a week of storms in October",
# nothing these documents follow refuses outright in the standard it answers.
test_storm_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"weekly-open-hours": 0,
		"in-season": true,
		"bad-weather": true,
		"hours-posted": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Open 6 hours a week in July",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_summer_short_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"weekly-open-hours": 6,
		"in-season": true,
		"bad-weather": false,
		"hours-posted": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Open 14 hours, with nothing posted",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_no_sign_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"weekly-open-hours": 14,
		"in-season": true,
		"bad-weather": false,
		"hours-posted": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Open 6 hours a week in July",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_summer_short_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"weekly-open-hours": 6,
		"in-season": true,
		"bad-weather": false,
		"hours-posted": true,
		"clause": "operations.fairgarden.org/policies/public-hours",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Open 14 hours, with nothing posted",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_no_sign_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"weekly-open-hours": 14,
		"in-season": true,
		"bad-weather": false,
		"hours-posted": false,
		"clause": "operations.fairgarden.org/policies/public-hours",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["open-to-the-public"].decision`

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
