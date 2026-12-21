# The examples of Committees of the Board, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["committees-of-the-board_test"]

import data.handbook.mlt.policies["committees-of-the-board"] as policy
import data.org.fairgarden.procedure.policies["committee-makeup"] as standard
import rego.v1

# Example: Three Directors, on a committee the Board created
# The number of its members is 3, the number of them who are Directors is 3,
# and a majority of the Board created it.
# The answer should be yes.

# METADATA
# title: "Three Directors, on a committee the Board created"
# custom:
#   example:
#     id: "all-well"
#     title: "Three Directors, on a committee the Board created"
#     facts:
#       "committee-size": 3
#       "directors-on-it": 3
#       "elected-by-majority": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"committee-size": 3,
		"directors-on-it": 3,
		"elected-by-majority": true,
	}}
	answer.allow == true
}

# Example: Two Directors
# The number of its members is 2, the number of them who are Directors is 2,
# and a majority of the Board created it.
# The answer should be no, because of (a).

# METADATA
# title: "Two Directors"
# custom:
#   example:
#     id: "not-three-directors"
#     title: "Two Directors"
#     facts:
#       "committee-size": 2
#       "directors-on-it": 2
#       "elected-by-majority": true
#     expect: {allow: false, because: ["three-directors"]}
test_not_three_directors if {
	answer := policy.decision with input as {"facts": {
		"committee-size": 2,
		"directors-on-it": 2,
		"elected-by-majority": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"three-directors"}
}

# Example: Three Directors and a volunteer
# The number of its members is 4, the number of them who are Directors is 3,
# and a majority of the Board created it.
# The answer should be no, because of (b).

# METADATA
# title: "Three Directors and a volunteer"
# custom:
#   example:
#     id: "not-all-directors"
#     title: "Three Directors and a volunteer"
#     facts:
#       "committee-size": 4
#       "directors-on-it": 3
#       "elected-by-majority": true
#     expect: {allow: false, because: ["all-directors"]}
test_not_all_directors if {
	answer := policy.decision with input as {"facts": {
		"committee-size": 4,
		"directors-on-it": 3,
		"elected-by-majority": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"all-directors"}
}

# Example: Started by the President alone
# The number of its members is 3, the number of them who are Directors is 3,
# and the Board did not create it.
# The answer should be no, because of (c).

# METADATA
# title: "Started by the President alone"
# custom:
#   example:
#     id: "not-created"
#     title: "Started by the President alone"
#     facts:
#       "committee-size": 3
#       "directors-on-it": 3
#       "elected-by-majority": false
#     expect: {allow: false, because: ["created"]}
test_not_created if {
	answer := policy.decision with input as {"facts": {
		"committee-size": 3,
		"directors-on-it": 3,
		"elected-by-majority": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"created"}
}

# What it allows in "Three Directors, on a committee the Board created",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"committee-size": 3,
		"directors-on-it": 3,
		"elected-by-majority": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["committees-of-the-board"].decision`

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
