# The examples of A quorum of the Executive Committee, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-quorum-of-the-executive_test"]

import data.handbook.mlt.policies["a-quorum-of-the-executive"] as policy
import rego.v1

# Example: Three members, two of them officers
# The number of Executive Committee members present is 3
# and the number of officers present is 2.
# The answer should be yes.

# METADATA
# title: "Three members, two of them officers"
# custom:
#   example:
#     id: "three-with-two-officers"
#     title: "Three members, two of them officers"
#     facts: {present: 3, "officers-present": 2}
#     expect: {allow: true}
test_three_with_two_officers if {
	answer := policy.decision with input as {"facts": {"present": 3, "officers-present": 2}}
	answer.allow == true
}

# Example: Two members, both officers
# The number of Executive Committee members present is 2
# and the number of officers present is 2.
# The answer should be no, because of (a).

# METADATA
# title: "Two members, both officers"
# custom:
#   example:
#     id: "two-members"
#     title: "Two members, both officers"
#     facts: {present: 2, "officers-present": 2}
#     expect: {allow: false, because: ["three"]}
test_two_members if {
	answer := policy.decision with input as {"facts": {"present": 2, "officers-present": 2}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"three"}
}

# Example: Four members, one of them an officer
# The number of Executive Committee members present is 4
# and the number of officers present is 1.
# The answer should be no, because of (b).

# METADATA
# title: "Four members, one of them an officer"
# custom:
#   example:
#     id: "one-officer"
#     title: "Four members, one of them an officer"
#     facts: {present: 4, "officers-present": 1}
#     expect: {allow: false, because: ["two-officers"]}
test_one_officer if {
	answer := policy.decision with input as {"facts": {"present": 4, "officers-present": 1}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-officers"}
}
