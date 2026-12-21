# The examples of Ending the license, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["ending-the-license_test"]

import data.handbook.mlt.policies["ending-the-license"] as policy
import data.org.fairgarden.membership.policies.leaving as standard
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A letter to the Board 30 days ahead
# The time between the written notice to MLT’s Board and the end is 30 days
# and the notice was in writing.
# The answer should be yes.

# METADATA
# title: "A letter to the Board 30 days ahead"
# custom:
#   example:
#     id: "a-month"
#     title: "A letter to the Board 30 days ahead"
#     facts: {"notice-days": 30, "in-writing": true}
#     expect: {allow: true}
test_a_month if {
	answer := policy.decision with input as {"facts": {"notice-days": 30, "in-writing": true}}
	answer.allow == true
}

# Example: A letter a week ahead
# The time between the written notice to MLT’s Board and the end is 7 days
# and the notice was in writing.
# The answer should be no, because of (a).

# METADATA
# title: "A letter a week ahead"
# custom:
#   example:
#     id: "a-week"
#     title: "A letter a week ahead"
#     facts: {"notice-days": 7, "in-writing": true}
#     expect: {allow: false, because: ["thirty-days"]}
test_a_week if {
	answer := policy.decision with input as {"facts": {"notice-days": 7, "in-writing": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"thirty-days"}
}

# Example: A phone call two months ahead
# The time between the written notice to MLT’s Board and the end is 60 days
# and the notice was not in writing.
# The answer should be no, because of (b).

# METADATA
# title: "A phone call two months ahead"
# custom:
#   example:
#     id: "phone"
#     title: "A phone call two months ahead"
#     facts: {"notice-days": 60, "in-writing": false}
#     expect: {allow: false, because: ["written"]}
test_phone if {
	answer := policy.decision with input as {"facts": {"notice-days": 60, "in-writing": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"written"}
}

# What it allows in "A letter to the Board 30 days ahead",
# nothing these documents follow refuses outright in the standard it answers.
test_a_month_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"notice-days": 30, "in-writing": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A letter a week ahead", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_a_week_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"notice-days": 7, "in-writing": true}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A phone call two months ahead",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_phone_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"notice-days": 60, "in-writing": false}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A letter a week ahead", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_a_week_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"notice-days": 7,
		"in-writing": true,
		"clause": "membership.fairgarden.org/policies/leaving",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A phone call two months ahead",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_phone_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"notice-days": 60,
		"in-writing": false,
		"clause": "membership.fairgarden.org/policies/leaving",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["ending-the-license"].decision`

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
