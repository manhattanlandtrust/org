# The examples of Getting into a garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["getting-into-a-garden_test"]

import data.handbook.mlt.policies["getting-into-a-garden"] as policy
import data.org.fairgarden.membership.policies.access as standard
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A member watering their bed early in the morning
# They are a member of the garden group and the garden is closed to the public.
# The answer should be yes.

# METADATA
# title: "A member watering their bed early in the morning"
# custom:
#   example:
#     id: "member"
#     title: "A member watering their bed early in the morning"
#     facts: {"is-member": true, "during-open-hours": false}
#     expect: {allow: true}
test_member if {
	answer := policy.decision with input as {"facts": {"is-member": true, "during-open-hours": false}}
	answer.allow == true
}

# Example: A neighbor during the posted open hours
# They are not a member of the garden group and the garden is open to
# the public.
# The answer should be yes.

# METADATA
# title: "A neighbor during the posted open hours"
# custom:
#   example:
#     id: "visitor"
#     title: "A neighbor during the posted open hours"
#     facts: {"is-member": false, "during-open-hours": true}
#     expect: {allow: true}
test_visitor if {
	answer := policy.decision with input as {"facts": {"is-member": false, "during-open-hours": true}}
	answer.allow == true
}

# Example: A neighbor after the garden has closed
# They are not a member of the garden group and the garden is closed to
# the public.
# The answer should be no.

# METADATA
# title: "A neighbor after the garden has closed"
# custom:
#   example:
#     id: "after-hours"
#     title: "A neighbor after the garden has closed"
#     facts: {"is-member": false, "during-open-hours": false}
#     expect: {allow: false, because: ["member-or-open"]}
test_after_hours if {
	answer := policy.decision with input as {"facts": {"is-member": false, "during-open-hours": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"member-or-open"}
}

# What it allows in "A member watering their bed early in the morning",
# nothing these documents follow refuses outright in the standard it answers.
test_member_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"is-member": true,
		"during-open-hours": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A neighbor during the posted open hours",
# nothing these documents follow refuses outright in the standard it answers.
test_visitor_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"is-member": false,
		"during-open-hours": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A neighbor after the garden has closed",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_after_hours_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"is-member": false,
		"during-open-hours": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A neighbor after the garden has closed",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_after_hours_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"is-member": false,
		"during-open-hours": false,
		"clause": "membership.fairgarden.org/policies/access",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["getting-into-a-garden"].decision`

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
