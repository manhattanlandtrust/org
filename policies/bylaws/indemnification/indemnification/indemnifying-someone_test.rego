# The examples of Indemnifying someone, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["indemnifying-someone_test"]

import data.handbook.mlt.policies["indemnifying-someone"] as policy
import rego.v1

# Example: A Director sued over a decision made in good faith
# They acted in good faith and they gained nothing they were not entitled to.
# The answer should be yes.

# METADATA
# title: "A Director sued over a decision made in good faith"
# custom:
#   example:
#     id: "all-well"
#     title: "A Director sued over a decision made in good faith"
#     facts: {"bad-faith-or-dishonesty": false, "personal-gain": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"bad-faith-or-dishonesty": false, "personal-gain": false}}
	answer.allow == true
}

# Example: An officer who hid what they knew
# What they did was in bad faith, or deliberately dishonest,
# and material to the case and they gained nothing they were not entitled to.
# The answer should be no, because of (a).

# METADATA
# title: "An officer who hid what they knew"
# custom:
#   example:
#     id: "not-good-faith"
#     title: "An officer who hid what they knew"
#     facts: {"bad-faith-or-dishonesty": true, "personal-gain": false}
#     expect: {allow: false, because: ["good-faith"]}
test_not_good_faith if {
	answer := policy.decision with input as {"facts": {"bad-faith-or-dishonesty": true, "personal-gain": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"good-faith"}
}

# Example: A Director who took a kickback
# They acted in good faith and they gained a profit
# or advantage they were not entitled to.
# The answer should be no, because of (b).

# METADATA
# title: "A Director who took a kickback"
# custom:
#   example:
#     id: "not-no-gain"
#     title: "A Director who took a kickback"
#     facts: {"bad-faith-or-dishonesty": false, "personal-gain": true}
#     expect: {allow: false, because: ["no-gain"]}
test_not_no_gain if {
	answer := policy.decision with input as {"facts": {"bad-faith-or-dishonesty": false, "personal-gain": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-gain"}
}
