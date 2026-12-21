# The examples of Using a garden’s membership list, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["using-a-garden-membership-list_test"]

import data.handbook.mlt.policies["using-a-garden-membership-list"] as policy
import data.org.fairgarden.documents.policies["membership-list"] as standard
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: Sending every gardener notice of the Annual Meeting
# It is to tell the members of MLT’s meetings and activities,
# the garden group has not approved it, and MLT’s Board of Directors has not
# approved it.
# The answer should be yes.

# METADATA
# title: "Sending every gardener notice of the Annual Meeting"
# custom:
#   example:
#     id: "annual-meeting"
#     title: "Sending every gardener notice of the Annual Meeting"
#     facts:
#       "for-notices": true
#       "group-approved": false
#       "board-approved": false
#     expect: {allow: true}
test_annual_meeting if {
	answer := policy.decision with input as {"facts": {
		"for-notices": true,
		"group-approved": false,
		"board-approved": false,
	}}
	answer.allow == true
}

# Example: A fundraising appeal to every gardener, nobody asked
# It is for something other than telling the members of MLT’s meetings
# and activities, the garden group has not approved it,
# and MLT’s Board of Directors has not approved it.
# The answer should be no.

# METADATA
# title: "A fundraising appeal to every gardener, nobody asked"
# custom:
#   example:
#     id: "fundraising"
#     title: "A fundraising appeal to every gardener, nobody asked"
#     facts:
#       "for-notices": false
#       "group-approved": false
#       "board-approved": false
#     expect: {allow: false, because: ["notices-only"]}
test_fundraising if {
	answer := policy.decision with input as {"facts": {
		"for-notices": false,
		"group-approved": false,
		"board-approved": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notices-only"}
}

# Example: A survey both the garden and the Board approved
# It is for something other than telling the members of MLT’s meetings
# and activities, the garden group approved it, and MLT’s Board of Directors
# approved it.
# The answer should be yes.

# METADATA
# title: "A survey both the garden and the Board approved"
# custom:
#   example:
#     id: "approved"
#     title: "A survey both the garden and the Board approved"
#     facts:
#       "for-notices": false
#       "group-approved": true
#       "board-approved": true
#     expect: {allow: true}
test_approved if {
	answer := policy.decision with input as {"facts": {
		"for-notices": false,
		"group-approved": true,
		"board-approved": true,
	}}
	answer.allow == true
}

# What it allows in "Sending every gardener notice of the Annual Meeting",
# nothing these documents follow refuses outright in the standard it answers.
test_annual_meeting_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"for-notices": true,
		"group-approved": false,
		"board-approved": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A survey both the garden and the Board approved",
# nothing these documents follow refuses outright in the standard it answers.
test_approved_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"for-notices": false,
		"group-approved": true,
		"board-approved": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A fundraising appeal to every gardener, nobody asked",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_fundraising_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"for-notices": false,
		"group-approved": false,
		"board-approved": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A fundraising appeal to every gardener, nobody asked",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_fundraising_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"for-notices": false,
		"group-approved": false,
		"board-approved": false,
		"clause": "documents.fairgarden.org/policies/membership-list",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["using-a-garden-membership-list"].decision`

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
