# The examples of Events that need a permit, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["events-that-need-a-permit_test"]

import data.handbook.mlt.policies["events-that-need-a-permit"] as policy
import data.org.fairgarden.events.policies.permits as standard
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A street festival asked for 150 days ahead, approved,
# with its insurance sent to MLT
# The group asked MLT’s Garden Operations Committee in writing,
# the time between asking and the event is 150 days,
# the Garden Operations Committee approved it, and MLT has a copy of any extra
# insurance the group got for it.
# The answer should be yes.

# METADATA
# title: "A street festival asked for 150 days ahead, approved, with its insurance sent to MLT"
# custom:
#   example:
#     id: "a-festival"
#     title: "A street festival asked for 150 days ahead, approved,
#       with its insurance sent to MLT"
#     facts:
#       "asked-in-writing": true
#       "days-ahead": 150
#       "committee-approved": true
#       "insurance-shared": true
#     expect: {allow: true}
test_a_festival if {
	answer := policy.decision with input as {"facts": {
		"asked-in-writing": true,
		"days-ahead": 150,
		"committee-approved": true,
		"insurance-shared": true,
	}}
	answer.allow == true
}

# Example: Asked for 60 days ahead
# The group asked MLT’s Garden Operations Committee in writing,
# the time between asking and the event is 60 days,
# the Garden Operations Committee approved it, and MLT has a copy of any extra
# insurance the group got for it.
# The answer should be no, because of (b).

# METADATA
# title: "Asked for 60 days ahead"
# custom:
#   example:
#     id: "too-late"
#     title: "Asked for 60 days ahead"
#     facts:
#       "asked-in-writing": true
#       "days-ahead": 60
#       "committee-approved": true
#       "insurance-shared": true
#     expect: {allow: false, because: ["in-time"]}
test_too_late if {
	answer := policy.decision with input as {"facts": {
		"asked-in-writing": true,
		"days-ahead": 60,
		"committee-approved": true,
		"insurance-shared": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-time"}
}

# Example: Asked in time, and still waiting to hear
# The group asked MLT’s Garden Operations Committee in writing,
# the time between asking and the event is 130 days,
# the Garden Operations Committee has not approved it,
# and MLT has a copy of any extra insurance the group got for it.
# The answer should be no, because of (c).

# METADATA
# title: "Asked in time, and still waiting to hear"
# custom:
#   example:
#     id: "not-yet"
#     title: "Asked in time, and still waiting to hear"
#     facts:
#       "asked-in-writing": true
#       "days-ahead": 130
#       "committee-approved": false
#       "insurance-shared": true
#     expect: {allow: false, because: ["approved"]}
test_not_yet if {
	answer := policy.decision with input as {"facts": {
		"asked-in-writing": true,
		"days-ahead": 130,
		"committee-approved": false,
		"insurance-shared": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "A street festival asked for 150 days ahead, approved,
# with its insurance sent to MLT", nothing these documents follow refuses
# outright in the standard it answers.
test_a_festival_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"asked-in-writing": true,
		"days-ahead": 150,
		"committee-approved": true,
		"insurance-shared": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Asked for 60 days ahead", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_too_late_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"asked-in-writing": true,
		"days-ahead": 60,
		"committee-approved": true,
		"insurance-shared": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Asked in time, and still waiting to hear",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_yet_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"asked-in-writing": true,
		"days-ahead": 130,
		"committee-approved": false,
		"insurance-shared": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Asked for 60 days ahead", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_too_late_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"asked-in-writing": true,
		"days-ahead": 60,
		"committee-approved": true,
		"insurance-shared": true,
		"clause": "events.fairgarden.org/policies/permits",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Asked in time, and still waiting to hear",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_yet_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"asked-in-writing": true,
		"days-ahead": 130,
		"committee-approved": false,
		"insurance-shared": true,
		"clause": "events.fairgarden.org/policies/permits",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["events-that-need-a-permit"].decision`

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
