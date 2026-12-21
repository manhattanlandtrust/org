# The examples of The Board’s make-up, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["the-boards-make-up_test"]

import data.handbook.mlt.policies["the-boards-make-up"] as policy
import data.org.fairgarden.membership.policies["board-makeup"] as standard
import rego.v1

# Example: Seven gardeners and four Resource People
# The number of Directors is 11 and the number of Directors
# who are Gardeners from the Member Gardens is 7 (63.6%).
# The answer should be yes.

# METADATA
# title: "Seven gardeners and four Resource People"
# custom:
#   example:
#     id: "all-well"
#     title: "Seven gardeners and four Resource People"
#     facts: {directors: 11, "member-directors": 7}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"directors": 11, "member-directors": 7}}
	answer.allow == true
}

# Example: Seventeen Directors
# The number of Directors is 17 and the number of Directors
# who are Gardeners from the Member Gardens is 10 (58.8%).
# The answer should be no, because of (a).

# METADATA
# title: "Seventeen Directors"
# custom:
#   example:
#     id: "not-fifteen"
#     title: "Seventeen Directors"
#     facts: {directors: 17, "member-directors": 10}
#     expect: {allow: false, because: ["fifteen"]}
test_not_fifteen if {
	answer := policy.decision with input as {"facts": {"directors": 17, "member-directors": 10}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"fifteen"}
}

# Example: Five gardeners of eleven
# The number of Directors is 11 and the number of Directors
# who are Gardeners from the Member Gardens is 5 (45.5%).
# The answer should be no, because of (b).

# METADATA
# title: "Five gardeners of eleven"
# custom:
#   example:
#     id: "not-gardeners"
#     title: "Five gardeners of eleven"
#     facts: {directors: 11, "member-directors": 5}
#     expect: {allow: false, because: ["gardeners"]}
test_not_gardeners if {
	answer := policy.decision with input as {"facts": {"directors": 11, "member-directors": 5}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"gardeners"}
}

# What it allows in "Seven gardeners and four Resource People",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"directors": 11, "member-directors": 7}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["the-boards-make-up"].decision`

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
