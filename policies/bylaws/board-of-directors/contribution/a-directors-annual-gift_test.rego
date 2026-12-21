# The examples of A Director’s annual gift, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-directors-annual-gift_test"]

import data.handbook.mlt.policies["a-directors-annual-gift"] as policy
import data.org.fairgarden.donations.policies["board-giving"] as standard
import rego.v1

# Example: A gift in June
# The Director has made a gift to MLT this fiscal year
# and it was made between May 1 and October 31.
# The answer should be yes.

# METADATA
# title: "A gift in June"
# custom:
#   example:
#     id: "all-well"
#     title: "A gift in June"
#     facts: {"gave-this-year": true, "gave-in-window": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"gave-this-year": true, "gave-in-window": true}}
	answer.allow == true
}

# Example: No gift yet this year
# The Director has made no gift this fiscal year and it was made outside May 1
# to October 31.
# The answer should be no, because of (a).

# METADATA
# title: "No gift yet this year"
# custom:
#   example:
#     id: "not-gave"
#     title: "No gift yet this year"
#     facts: {"gave-this-year": false, "gave-in-window": false}
#     expect: {allow: false, because: ["gave"]}
test_not_gave if {
	answer := policy.decision with input as {"facts": {"gave-this-year": false, "gave-in-window": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"gave"}
}

# Example: A gift in January
# The Director has made a gift to MLT this fiscal year
# and it was made outside May 1 to October 31.
# The answer should be no, because of (b).

# METADATA
# title: "A gift in January"
# custom:
#   example:
#     id: "not-window"
#     title: "A gift in January"
#     facts: {"gave-this-year": true, "gave-in-window": false}
#     expect: {allow: false, because: ["window"]}
test_not_window if {
	answer := policy.decision with input as {"facts": {"gave-this-year": true, "gave-in-window": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"window"}
}

# What it allows in "A gift in June", nothing these documents follow refuses
# outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"gave-this-year": true,
		"gave-in-window": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["a-directors-annual-gift"].decision`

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
