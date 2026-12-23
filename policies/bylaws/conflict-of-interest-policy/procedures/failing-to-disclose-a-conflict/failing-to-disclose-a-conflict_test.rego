# The examples of Failing to disclose a conflict, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["failing-to-disclose-a-conflict_test"]

import data.handbook.mlt.policies["failing-to-disclose-a-conflict"] as policy
import rego.v1

# Example: Told, heard, looked into, and found to have kept it back
# The member was told why it is believed they failed to disclose one,
# the member had the opportunity to explain, and having heard them,
# and looked further as the circumstances warrant,
# it determined they failed to disclose one.
# The answer should be yes.

# METADATA
# title: "Told, heard, looked into, and found to have kept it back"
# custom:
#   example:
#     id: "all-well"
#     title: "Told, heard, looked into, and found to have kept it back"
#     facts:
#       "told-the-basis": true
#       "could-explain": true
#       "found-to-have-failed": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"told-the-basis": true,
		"could-explain": true,
		"found-to-have-failed": true,
	}}
	answer.allow == true
}

# Example: A Director removed, and never told why
# The member was not told why, the member had the opportunity to explain,
# and having heard them, and looked further as the circumstances warrant,
# it determined they failed to disclose one.
# The answer should be no, because of (a).

# METADATA
# title: "A Director removed, and never told why"
# custom:
#   example:
#     id: "not-told-the-basis"
#     title: "A Director removed, and never told why"
#     facts:
#       "told-the-basis": false
#       "could-explain": true
#       "found-to-have-failed": true
#     expect: {allow: false, because: ["told-the-basis"]}
test_not_told_the_basis if {
	answer := policy.decision with input as {"facts": {
		"told-the-basis": false,
		"could-explain": true,
		"found-to-have-failed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"told-the-basis"}
}

# Example: Decided before they answered
# The member was told why it is believed they failed to disclose one,
# the member had no opportunity to explain, and having heard them,
# and looked further as the circumstances warrant,
# it determined they failed to disclose one.
# The answer should be no, because of (b).

# METADATA
# title: "Decided before they answered"
# custom:
#   example:
#     id: "not-could-explain"
#     title: "Decided before they answered"
#     facts:
#       "told-the-basis": true
#       "could-explain": false
#       "found-to-have-failed": true
#     expect: {allow: false, because: ["could-explain"]}
test_not_could_explain if {
	answer := policy.decision with input as {"facts": {
		"told-the-basis": true,
		"could-explain": false,
		"found-to-have-failed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"could-explain"}
}

# Example: A rumor, and nothing found
# The member was told why it is believed they failed to disclose one,
# the member had the opportunity to explain, and it has not determined
# that they failed to disclose one.
# The answer should be no, because of (c).

# METADATA
# title: "A rumor, and nothing found"
# custom:
#   example:
#     id: "not-found-to-have-failed"
#     title: "A rumor, and nothing found"
#     facts:
#       "told-the-basis": true
#       "could-explain": true
#       "found-to-have-failed": false
#     expect: {allow: false, because: ["found-to-have-failed"]}
test_not_found_to_have_failed if {
	answer := policy.decision with input as {"facts": {
		"told-the-basis": true,
		"could-explain": true,
		"found-to-have-failed": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"found-to-have-failed"}
}
