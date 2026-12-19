# The examples of A quorum of the Member Gardens, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["members-meeting-quorum_test"]

import data.handbook.mlt.policies["members-meeting-quorum"] as policy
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
