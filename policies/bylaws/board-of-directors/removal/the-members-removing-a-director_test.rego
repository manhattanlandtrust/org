# The examples of The Members removing a Director, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-members-removing-a-director_test"]

import data.handbook.mlt.policies["the-members-removing-a-director"] as policy
import data.org.fairgarden.membership.policies["removal-by-members"] as standard
import rego.v1

# Example: Sixteen of thirty gardens vote to remove, after written notice
# The number of Member Gardens voting to remove is 16 (53.3%),
# the number of Member Gardens is 30, and every Member
# and Director had written notice of the reasons first.
# The answer should be yes.

# METADATA
# title: "Sixteen of thirty gardens vote to remove, after written notice"
# custom:
#   example:
#     id: "all-well"
#     title: "Sixteen of thirty gardens vote to remove, after written notice"
#     facts: {"votes-for": 16, "all-members": 30, "notice-given": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"votes-for": 16, "all-members": 30, "notice-given": true}}
	answer.allow == true
}

# Example: Fifteen of thirty gardens
# The number of Member Gardens voting to remove is 15 (50%),
# the number of Member Gardens is 30, and every Member
# and Director had written notice of the reasons first.
# The answer should be no, because of (a).

# METADATA
# title: "Fifteen of thirty gardens"
# custom:
#   example:
#     id: "not-majority"
#     title: "Fifteen of thirty gardens"
#     facts: {"votes-for": 15, "all-members": 30, "notice-given": true}
#     expect: {allow: false, because: ["majority"]}
test_not_majority if {
	answer := policy.decision with input as {"facts": {"votes-for": 15, "all-members": 30, "notice-given": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# Example: Without written notice of why
# The number of Member Gardens voting to remove is 16 (53.3%),
# the number of Member Gardens is 30, and not everyone had written notice of
# the reasons.
# The answer should be no, because of (b).

# METADATA
# title: "Without written notice of why"
# custom:
#   example:
#     id: "not-notice"
#     title: "Without written notice of why"
#     facts: {"votes-for": 16, "all-members": 30, "notice-given": false}
#     expect: {allow: false, because: ["notice"]}
test_not_notice if {
	answer := policy.decision with input as {"facts": {"votes-for": 16, "all-members": 30, "notice-given": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notice"}
}

# What it allows in "Sixteen of thirty gardens vote to remove,
# after written notice", nothing these documents follow refuses outright in the
# standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"votes-for": 16,
		"all-members": 30,
		"notice-given": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["the-members-removing-a-director"].decision`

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
