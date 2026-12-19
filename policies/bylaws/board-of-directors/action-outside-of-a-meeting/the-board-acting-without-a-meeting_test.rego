# The examples of The Board acting without a meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-board-acting-without-a-meeting_test"]

import data.handbook.mlt.policies["the-board-acting-without-a-meeting"] as policy
import rego.v1

# Example: All twelve Directors sign
# The number of Directors, or committee members, who consented in writing is 12,
# the number of Directors, or committee members is 12,
# and each consent is signed, or can be told to come from the Director.
# The answer should be yes.

# METADATA
# title: "All twelve Directors sign"
# custom:
#   example:
#     id: "all-well"
#     title: "All twelve Directors sign"
#     facts: {consenting: 12, eligible: 12, "consents-kept": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"consenting": 12, "eligible": 12, "consents-kept": true}}
	answer.allow == true
}

# Example: Eleven of twelve sign
# The number of Directors, or committee members, who consented in writing is 11,
# the number of Directors, or committee members is 12,
# and each consent is signed, or can be told to come from the Director.
# The answer should be no, because of (a).

# METADATA
# title: "Eleven of twelve sign"
# custom:
#   example:
#     id: "not-everyone"
#     title: "Eleven of twelve sign"
#     facts: {consenting: 11, eligible: 12, "consents-kept": true}
#     expect: {allow: false, because: ["everyone"]}
test_not_everyone if {
	answer := policy.decision with input as {"facts": {"consenting": 11, "eligible": 12, "consents-kept": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"everyone"}
}

# Example: A consent nobody can trace
# The number of Directors, or committee members, who consented in writing is 12,
# the number of Directors, or committee members is 12,
# and some consents cannot be told to come from their Director.
# The answer should be no, because of (b).

# METADATA
# title: "A consent nobody can trace"
# custom:
#   example:
#     id: "not-kept"
#     title: "A consent nobody can trace"
#     facts: {consenting: 12, eligible: 12, "consents-kept": false}
#     expect: {allow: false, because: ["kept"]}
test_not_kept if {
	answer := policy.decision with input as {"facts": {"consenting": 12, "eligible": 12, "consents-kept": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kept"}
}
