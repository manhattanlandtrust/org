# The examples of A Member Garden in good standing, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["member-garden-in-good-standing_test"]

import data.handbook.mlt.policies["member-garden-in-good-standing"] as policy
import data.org.fairgarden.membership.policies["good-standing"] as standard
import rego.v1

# Example: A garden that has signed its license, pays its dues
# and comes to the meetings
# The garden complies with the bylaws, policies and rules of MLT,
# the garden has signed the Garden License Agreement and complies with it,
# the garden attends and takes part in MLT’s meetings,
# the Annual Meeting and committee meetings among them,
# the garden has paid the dues the Board of Directors has set,
# and the Member Garden meets the Board’s additional criteria.
# The answer should be yes.

# METADATA
# title: "A garden that has signed its license, pays its dues and comes to the meetings"
# custom:
#   example:
#     id: "doing-its-part"
#     title: "A garden that has signed its license,
#       pays its dues and comes to the meetings"
#     facts:
#       "follows-rules": true
#       "agreement-kept": true
#       "takes-part": true
#       "dues-paid": true
#       "meets-additional-criteria": true
#     expect: {allow: true}
test_doing_its_part if {
	answer := policy.decision with input as {"facts": {
		"follows-rules": true,
		"agreement-kept": true,
		"takes-part": true,
		"dues-paid": true,
		"meets-additional-criteria": true,
	}}
	answer.allow == true
}

# Example: A garden that has not signed the license agreement
# The garden complies with the bylaws, policies and rules of MLT,
# the garden has not signed the Garden License Agreement,
# or does not comply with it, the garden attends and takes part in MLT’s
# meetings, the Annual Meeting and committee meetings among them,
# the garden has paid the dues the Board of Directors has set,
# and the Member Garden meets the Board’s additional criteria.
# The answer should be no, because of (b).

# METADATA
# title: "A garden that has not signed the license agreement"
# custom:
#   example:
#     id: "no-license"
#     title: "A garden that has not signed the license agreement"
#     facts:
#       "follows-rules": true
#       "agreement-kept": false
#       "takes-part": true
#       "dues-paid": true
#       "meets-additional-criteria": true
#     expect: {allow: false, because: ["licensed"]}
test_no_license if {
	answer := policy.decision with input as {"facts": {
		"follows-rules": true,
		"agreement-kept": false,
		"takes-part": true,
		"dues-paid": true,
		"meets-additional-criteria": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"licensed"}
}

# Example: A garden that never sends anyone to a meeting
# The garden complies with the bylaws, policies and rules of MLT,
# the garden has signed the Garden License Agreement and complies with it,
# the garden does not attend or take part in MLT’s meetings,
# the garden has paid the dues the Board of Directors has set,
# and the Member Garden meets the Board’s additional criteria.
# The answer should be no, because of (c).

# METADATA
# title: "A garden that never sends anyone to a meeting"
# custom:
#   example:
#     id: "never-comes"
#     title: "A garden that never sends anyone to a meeting"
#     facts:
#       "follows-rules": true
#       "agreement-kept": true
#       "takes-part": false
#       "dues-paid": true
#       "meets-additional-criteria": true
#     expect: {allow: false, because: ["takes-part"]}
test_never_comes if {
	answer := policy.decision with input as {"facts": {
		"follows-rules": true,
		"agreement-kept": true,
		"takes-part": false,
		"dues-paid": true,
		"meets-additional-criteria": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"takes-part"}
}

# Example: A garden behind on its dues
# The garden complies with the bylaws, policies and rules of MLT,
# the garden has signed the Garden License Agreement and complies with it,
# the garden attends and takes part in MLT’s meetings,
# the Annual Meeting and committee meetings among them,
# the garden has not paid the dues the Board of Directors has set,
# and the Member Garden meets the Board’s additional criteria.
# The answer should be no, because of (d).

# METADATA
# title: "A garden behind on its dues"
# custom:
#   example:
#     id: "behind-on-dues"
#     title: "A garden behind on its dues"
#     facts:
#       "follows-rules": true
#       "agreement-kept": true
#       "takes-part": true
#       "dues-paid": false
#       "meets-additional-criteria": true
#     expect: {allow: false, because: ["dues"]}
test_behind_on_dues if {
	answer := policy.decision with input as {"facts": {
		"follows-rules": true,
		"agreement-kept": true,
		"takes-part": true,
		"dues-paid": false,
		"meets-additional-criteria": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"dues"}
}

# Example: A garden that has signed its license, pays its dues
# and comes to the meetings, but not what the Board added
# The garden complies with the bylaws, policies and rules of MLT,
# the garden has signed the Garden License Agreement and complies with it,
# the garden attends and takes part in MLT’s meetings,
# the Annual Meeting and committee meetings among them,
# the garden has paid the dues the Board of Directors has set,
# and the Member Garden does not meet the Board’s additional criteria.
# The answer should be no, because of (e).

# METADATA
# title: "A garden that has signed its license, pays its dues and comes to the meetings, but not what the Board added"
# custom:
#   example:
#     id: "not-meets-additional-criteria"
#     title: "A garden that has signed its license,
#       pays its dues and comes to the meetings, but not what the Board added"
#     facts:
#       "follows-rules": true
#       "agreement-kept": true
#       "takes-part": true
#       "dues-paid": true
#       "meets-additional-criteria": false
#     expect: {allow: false, because: ["meets-additional-criteria"]}
test_not_meets_additional_criteria if {
	answer := policy.decision with input as {"facts": {
		"follows-rules": true,
		"agreement-kept": true,
		"takes-part": true,
		"dues-paid": true,
		"meets-additional-criteria": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"meets-additional-criteria"}
}

# What it allows in "A garden that has signed its license,
# pays its dues and comes to the meetings", nothing these documents follow
# refuses outright in the standard it answers.
test_doing_its_part_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"follows-rules": true,
		"agreement-kept": true,
		"takes-part": true,
		"dues-paid": true,
		"meets-additional-criteria": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["member-garden-in-good-standing"].decision`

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
