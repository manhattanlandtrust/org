# The examples of Taking part from elsewhere, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["taking-part-from-elsewhere_test"]

import data.handbook.mlt.policies["taking-part-from-elsewhere"] as policy
import data.org.fairgarden.meetings.policies["remote-participation"] as standard
import rego.v1

# Example: A video call where everyone hears everyone
# Everyone taking part can hear each other at once, and take part in everything.
# The answer should be yes.

# METADATA
# title: "A video call where everyone hears everyone"
# custom:
#   example:
#     id: "all-well"
#     title: "A video call where everyone hears everyone"
#     facts: {"all-can-hear": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"all-can-hear": true}}
	answer.allow == true
}

# Example: A text chat
# Not everyone can hear each other.
# The answer should be no.

# METADATA
# title: "A text chat"
# custom:
#   example:
#     id: "not-hear"
#     title: "A text chat"
#     facts: {"all-can-hear": false}
#     expect: {allow: false, because: ["hear"]}
test_not_hear if {
	answer := policy.decision with input as {"facts": {"all-can-hear": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"hear"}
}

# What it allows in "A video call where everyone hears everyone",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"all-can-hear": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["taking-part-from-elsewhere"].decision`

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
