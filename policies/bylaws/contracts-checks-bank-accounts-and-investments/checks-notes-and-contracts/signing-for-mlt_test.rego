# The examples of Signing for MLT, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["signing-for-mlt_test"]

import data.handbook.mlt.policies["signing-for-mlt"] as policy
import data.org.fairgarden.finances.policies["signing-authority"] as standard
import rego.v1

# Example: The President signs a contract the Board authorized
# Whoever signs is authorized by the Board, generally or for this,
# the Board asked for no other signature, and nobody else signed.
# The answer should be yes.

# METADATA
# title: "The President signs a contract the Board authorized"
# custom:
#   example:
#     id: "all-well"
#     title: "The President signs a contract the Board authorized"
#     facts:
#       "board-authorized": true
#       "extra-signature-required": false
#       "extra-signature-given": false
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"board-authorized": true,
		"extra-signature-required": false,
		"extra-signature-given": false,
	}}
	answer.allow == true
}

# Example: A Director signs a lease on their own
# Whoever signs is not authorized by the Board, the Board asked for no other
# signature, and nobody else signed.
# The answer should be no, because of (a).

# METADATA
# title: "A Director signs a lease on their own"
# custom:
#   example:
#     id: "not-authorized"
#     title: "A Director signs a lease on their own"
#     facts:
#       "board-authorized": false
#       "extra-signature-required": false
#       "extra-signature-given": false
#     expect: {allow: false, because: ["authorized"]}
test_not_authorized if {
	answer := policy.decision with input as {"facts": {
		"board-authorized": false,
		"extra-signature-required": false,
		"extra-signature-given": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"authorized"}
}

# Example: Signed alone where the Board asked for two
# Whoever signs is authorized by the Board, generally or for this,
# the Board asked for another signature, and nobody else signed.
# The answer should be no, because of (b).

# METADATA
# title: "Signed alone where the Board asked for two"
# custom:
#   example:
#     id: "not-second"
#     title: "Signed alone where the Board asked for two"
#     facts:
#       "board-authorized": true
#       "extra-signature-required": true
#       "extra-signature-given": false
#     expect: {allow: false, because: ["second"]}
test_not_second if {
	answer := policy.decision with input as {"facts": {
		"board-authorized": true,
		"extra-signature-required": true,
		"extra-signature-given": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"second"}
}

# What it allows in "The President signs a contract the Board authorized",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"board-authorized": true,
		"extra-signature-required": false,
		"extra-signature-given": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["signing-for-mlt"].decision`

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
