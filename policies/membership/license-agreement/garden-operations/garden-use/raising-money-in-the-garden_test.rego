# The examples of Raising money in the garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["raising-money-in-the-garden_test"]

import data.handbook.mlt.policies["raising-money-in-the-garden"] as policy
import data.org.fairgarden.events.policies.fundraising as standard
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A plant sale MLT approved, for the garden
# MLT approved the activity and everything it raises, less reasonable costs,
# goes to the garden group, MLT or another tax-exempt charity.
# The answer should be yes.

# METADATA
# title: "A plant sale MLT approved, for the garden"
# custom:
#   example:
#     id: "plant-sale"
#     title: "A plant sale MLT approved, for the garden"
#     facts: {approved: true, "all-to-charity": true}
#     expect: {allow: true}
test_plant_sale if {
	answer := policy.decision with input as {"facts": {"approved": true, "all-to-charity": true}}
	answer.allow == true
}

# Example: A plant sale where the organizer keeps half
# MLT approved the activity and some of what it raises goes elsewhere.
# The answer should be no, because of (b).

# METADATA
# title: "A plant sale where the organizer keeps half"
# custom:
#   example:
#     id: "own-pocket"
#     title: "A plant sale where the organizer keeps half"
#     facts: {approved: true, "all-to-charity": false}
#     expect: {allow: false, because: ["charitable"]}
test_own_pocket if {
	answer := policy.decision with input as {"facts": {"approved": true, "all-to-charity": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"charitable"}
}

# Example: A bake sale nobody asked MLT about
# MLT has not approved the activity and everything it raises,
# less reasonable costs, goes to the garden group,
# MLT or another tax-exempt charity.
# The answer should be no, because of (a).

# METADATA
# title: "A bake sale nobody asked MLT about"
# custom:
#   example:
#     id: "unapproved"
#     title: "A bake sale nobody asked MLT about"
#     facts: {approved: false, "all-to-charity": true}
#     expect: {allow: false, because: ["approved"]}
test_unapproved if {
	answer := policy.decision with input as {"facts": {"approved": false, "all-to-charity": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "A plant sale MLT approved, for the garden",
# nothing these documents follow refuses outright in the standard it answers.
test_plant_sale_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"approved": true,
		"all-to-charity": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A plant sale where the organizer keeps half",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_own_pocket_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"approved": true,
		"all-to-charity": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A bake sale nobody asked MLT about",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_unapproved_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"approved": false,
		"all-to-charity": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A plant sale where the organizer keeps half",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_own_pocket_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"approved": true,
		"all-to-charity": false,
		"clause": "events.fairgarden.org/policies/fundraising",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A bake sale nobody asked MLT about",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_unapproved_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"approved": false,
		"all-to-charity": true,
		"clause": "events.fairgarden.org/policies/fundraising",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["raising-money-in-the-garden"].decision`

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
