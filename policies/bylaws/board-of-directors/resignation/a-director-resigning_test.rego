# The examples of A Director resigning, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-director-resigning_test"]

import data.handbook.mlt.policies["a-director-resigning"] as policy
import data.org.fairgarden.membership.policies.resignation as standard
import rego.v1

# Example: A letter to the President
# The Director resigned in writing.
# The answer should be yes.

# METADATA
# title: "A letter to the President"
# custom:
#   example:
#     id: "all-well"
#     title: "A letter to the President"
#     facts: {"in-writing": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"in-writing": true}}
	answer.allow == true
}

# Example: Said in passing at a meeting
# The Director did not resign in writing.
# The answer should be no.

# METADATA
# title: "Said in passing at a meeting"
# custom:
#   example:
#     id: "not-written"
#     title: "Said in passing at a meeting"
#     facts: {"in-writing": false}
#     expect: {allow: false, because: ["written"]}
test_not_written if {
	answer := policy.decision with input as {"facts": {"in-writing": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"written"}
}

# What it allows in "A letter to the President", nothing these documents follow
# refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"in-writing": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["a-director-resigning"].decision`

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
