# The examples of Voting on the Board, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["voting-on-the-board_test"]

import data.handbook.mlt.policies["voting-on-the-board"] as policy
import rego.v1

# Example: A Director
# They are a Director and they are not an Honorary or Ex-Officio Director.
# The answer should be yes.

# METADATA
# title: "A Director"
# custom:
#   example:
#     id: "all-well"
#     title: "A Director"
#     facts: {"is-director": true, honorary: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"is-director": true, "honorary": false}}
	answer.allow == true
}

# Example: A garden’s Representative, visiting
# They are not a Director and they are not an Honorary or Ex-Officio Director.
# The answer should be no, because of (a).

# METADATA
# title: "A garden’s Representative, visiting"
# custom:
#   example:
#     id: "not-director"
#     title: "A garden’s Representative, visiting"
#     facts: {"is-director": false, honorary: false}
#     expect: {allow: false, because: ["director"]}
test_not_director if {
	answer := policy.decision with input as {"facts": {"is-director": false, "honorary": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"director"}
}

# Example: An Honorary Director
# They are a Director and they are an Honorary or Ex-Officio Director.
# The answer should be no, because of (b).

# METADATA
# title: "An Honorary Director"
# custom:
#   example:
#     id: "not-not-honorary"
#     title: "An Honorary Director"
#     facts: {"is-director": true, honorary: true}
#     expect: {allow: false, because: ["not-honorary"]}
test_not_not_honorary if {
	answer := policy.decision with input as {"facts": {"is-director": true, "honorary": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-honorary"}
}
