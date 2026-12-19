# The examples of The Secretary’s duties, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-secretarys-duties_test"]

import data.handbook.mlt.policies["the-secretarys-duties"] as policy
import rego.v1

# Example: Minutes, notices and statements all done
# The minutes of every meeting of the Board and the Members were taken,
# every notice the bylaws ask for was given, and every annual conflict of
# interest statement was received.
# The answer should be yes.

# METADATA
# title: "Minutes, notices and statements all done"
# custom:
#   example:
#     id: "all-well"
#     title: "Minutes, notices and statements all done"
#     facts:
#       "minutes-taken": true
#       "notices-given": true
#       "statements-received": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"minutes-taken": true,
		"notices-given": true,
		"statements-received": true,
	}}
	answer.allow == true
}

# Example: No minutes of the March meeting
# Some minutes were not taken, every notice the bylaws ask for was given,
# and every annual conflict of interest statement was received.
# The answer should be no, because of (a).

# METADATA
# title: "No minutes of the March meeting"
# custom:
#   example:
#     id: "not-minutes"
#     title: "No minutes of the March meeting"
#     facts:
#       "minutes-taken": false
#       "notices-given": true
#       "statements-received": true
#     expect: {allow: false, because: ["minutes"]}
test_not_minutes if {
	answer := policy.decision with input as {"facts": {
		"minutes-taken": false,
		"notices-given": true,
		"statements-received": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"minutes"}
}

# Example: The annual meeting never announced
# The minutes of every meeting of the Board and the Members were taken,
# some notice was not given, and every annual conflict of interest statement
# was received.
# The answer should be no, because of (b).

# METADATA
# title: "The annual meeting never announced"
# custom:
#   example:
#     id: "not-notices"
#     title: "The annual meeting never announced"
#     facts:
#       "minutes-taken": true
#       "notices-given": false
#       "statements-received": true
#     expect: {allow: false, because: ["notices"]}
test_not_notices if {
	answer := policy.decision with input as {"facts": {
		"minutes-taken": true,
		"notices-given": false,
		"statements-received": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notices"}
}

# Example: A Director’s statement missing
# The minutes of every meeting of the Board and the Members were taken,
# every notice the bylaws ask for was given, and some statements were
# not received.
# The answer should be no, because of (c).

# METADATA
# title: "A Director’s statement missing"
# custom:
#   example:
#     id: "not-statements"
#     title: "A Director’s statement missing"
#     facts:
#       "minutes-taken": true
#       "notices-given": true
#       "statements-received": false
#     expect: {allow: false, because: ["statements"]}
test_not_statements if {
	answer := policy.decision with input as {"facts": {
		"minutes-taken": true,
		"notices-given": true,
		"statements-received": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"statements"}
}
