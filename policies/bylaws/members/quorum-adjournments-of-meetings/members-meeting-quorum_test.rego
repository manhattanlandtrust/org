# The examples of A quorum of the Member Gardens, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["members-meeting-quorum_test"]

import data.handbook.mlt.policies["members-meeting-quorum"] as policy
import data.org.fairgarden.meetings.policies.quorum as standard
import rego.v1

# Example: Seven of twelve Member Gardens present
# The number of Member Gardens present through their Representative
# or Alternate is 7 (58.3%) and the number of Member Gardens is 12.
# The answer should be yes.

# METADATA
# title: "Seven of twelve Member Gardens present"
# custom:
#   example:
#     id: "seven-of-twelve"
#     title: "Seven of twelve Member Gardens present"
#     facts: {"members-present": 7, "voting-members": 12}
#     expect: {allow: true}
test_seven_of_twelve if {
	answer := policy.decision with input as {"facts": {"members-present": 7, "voting-members": 12}}
	answer.allow == true
}

# Example: Six of twelve Member Gardens present
# The number of Member Gardens present through their Representative
# or Alternate is 6 (50%) and the number of Member Gardens is 12.
# The answer should be no.

# METADATA
# title: "Six of twelve Member Gardens present"
# custom:
#   example:
#     id: "six-of-twelve"
#     title: "Six of twelve Member Gardens present"
#     facts: {"members-present": 6, "voting-members": 12}
#     expect: {allow: false, because: ["majority-present"]}
test_six_of_twelve if {
	answer := policy.decision with input as {"facts": {"members-present": 6, "voting-members": 12}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority-present"}
}

# What it allows in "Seven of twelve Member Gardens present",
# nothing these documents follow refuses outright in the standard it answers.
test_seven_of_twelve_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"members-present": 7,
		"voting-members": 12,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["members-meeting-quorum"].decision`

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
