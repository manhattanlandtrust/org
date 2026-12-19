# The examples of Who presides, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.mlt.tests["who-presides_test"]

import data.handbook.mlt.policies["who-presides"] as policy
import rego.v1

# Example: Everyone is there
# The President is there, the Vice President is there, the Treasurer is there,
# and the Secretary is there.
# The answer should be the President.

# METADATA
# title: "Everyone is there"
# custom:
#   example:
#     id: "usual"
#     title: "Everyone is there"
#     facts:
#       "president-present": true
#       "vice-president-present": true
#       "treasurer-present": true
#       "secretary-present": true
#     expect: {outcome: "president"}
test_usual if {
	answer := policy.decision with input as {"facts": {
		"president-present": true,
		"vice-president-present": true,
		"treasurer-present": true,
		"secretary-present": true,
	}}
	answer.outcome == "president"
}

# Example: The President is away
# The President is not there, the Vice President is there,
# the Treasurer is there, and the Secretary is there.
# The answer should be the Vice President.

# METADATA
# title: "The President is away"
# custom:
#   example:
#     id: "president-away"
#     title: "The President is away"
#     facts:
#       "president-present": false
#       "vice-president-present": true
#       "treasurer-present": true
#       "secretary-present": true
#     expect: {outcome: "vice-president"}
test_president_away if {
	answer := policy.decision with input as {"facts": {
		"president-present": false,
		"vice-president-present": true,
		"treasurer-present": true,
		"secretary-present": true,
	}}
	answer.outcome == "vice-president"
}

# Example: Only the Treasurer of the officers is there
# The President is not there, the Vice President is not there,
# the Treasurer is there, and the Secretary is not there.
# The answer should be the Treasurer.

# METADATA
# title: "Only the Treasurer of the officers is there"
# custom:
#   example:
#     id: "only-treasurer"
#     title: "Only the Treasurer of the officers is there"
#     facts:
#       "president-present": false
#       "vice-president-present": false
#       "treasurer-present": true
#       "secretary-present": false
#     expect: {outcome: "treasurer"}
test_only_treasurer if {
	answer := policy.decision with input as {"facts": {
		"president-present": false,
		"vice-president-present": false,
		"treasurer-present": true,
		"secretary-present": false,
	}}
	answer.outcome == "treasurer"
}

# Example: Only the Secretary of the officers is there
# The President is not there, the Vice President is not there,
# the Treasurer is not there, and the Secretary is there.
# The answer should be the Secretary.

# METADATA
# title: "Only the Secretary of the officers is there"
# custom:
#   example:
#     id: "only-secretary"
#     title: "Only the Secretary of the officers is there"
#     facts:
#       "president-present": false
#       "vice-president-present": false
#       "treasurer-present": false
#       "secretary-present": true
#     expect: {outcome: "secretary"}
test_only_secretary if {
	answer := policy.decision with input as {"facts": {
		"president-present": false,
		"vice-president-present": false,
		"treasurer-present": false,
		"secretary-present": true,
	}}
	answer.outcome == "secretary"
}

# Example: No officer is there
# The President is not there, the Vice President is not there,
# the Treasurer is not there, and the Secretary is not there.
# The answer should be a chair elected at the start of the meeting.

# METADATA
# title: "No officer is there"
# custom:
#   example:
#     id: "no-officers"
#     title: "No officer is there"
#     facts:
#       "president-present": false
#       "vice-president-present": false
#       "treasurer-present": false
#       "secretary-present": false
#     expect: {outcome: "elected-chair"}
test_no_officers if {
	answer := policy.decision with input as {"facts": {
		"president-present": false,
		"vice-president-present": false,
		"treasurer-present": false,
		"secretary-present": false,
	}}
	answer.outcome == "elected-chair"
}
