# The examples of Signing a check, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["signing-a-check_test"]

import data.handbook.mlt.policies["signing-a-check"] as policy
import data.org.fairgarden.finances.policies["check-signing"] as standard
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Signed by the garden’s Chair and Treasurer
# The number of the four authorized signers who signed it is 2,
# the garden’s financial controls do not require an MLT signer on every check,
# and none of MLT’s signers signed it.
# The answer should be yes.

# METADATA
# title: "Signed by the garden’s Chair and Treasurer"
# custom:
#   example:
#     id: "garden-pair"
#     title: "Signed by the garden’s Chair and Treasurer"
#     facts:
#       "authorized-signatures": 2
#       "sponsor-signer-required": false
#       "sponsor-signed": false
#     expect: {allow: true}
test_garden_pair if {
	answer := policy.decision with input as {"facts": {
		"authorized-signatures": 2,
		"sponsor-signer-required": false,
		"sponsor-signed": false,
	}}
	answer.allow == true
}

# Example: Signed by the Treasurer alone
# The number of the four authorized signers who signed it is 1,
# the garden’s financial controls do not require an MLT signer on every check,
# and none of MLT’s signers signed it.
# The answer should be no, because of (a).

# METADATA
# title: "Signed by the Treasurer alone"
# custom:
#   example:
#     id: "one-signature"
#     title: "Signed by the Treasurer alone"
#     facts:
#       "authorized-signatures": 1
#       "sponsor-signer-required": false
#       "sponsor-signed": false
#     expect: {allow: false, because: ["two-signers"]}
test_one_signature if {
	answer := policy.decision with input as {"facts": {
		"authorized-signatures": 1,
		"sponsor-signer-required": false,
		"sponsor-signed": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-signers"}
}

# Example: Signed by two garden signers, where MLT requires one of its own
# The number of the four authorized signers who signed it is 2,
# the garden’s financial controls require an MLT signer on every check,
# and none of MLT’s signers signed it.
# The answer should be no, because of (b).

# METADATA
# title: "Signed by two garden signers, where MLT requires one of its own"
# custom:
#   example:
#     id: "tightened"
#     title: "Signed by two garden signers, where MLT requires one of its own"
#     facts:
#       "authorized-signatures": 2
#       "sponsor-signer-required": true
#       "sponsor-signed": false
#     expect: {allow: false, because: ["mlt-signer"]}
test_tightened if {
	answer := policy.decision with input as {"facts": {
		"authorized-signatures": 2,
		"sponsor-signer-required": true,
		"sponsor-signed": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"mlt-signer"}
}

# Example: Signed by the garden Treasurer and MLT’s Treasurer,
# where MLT requires one of its own
# The number of the four authorized signers who signed it is 2,
# the garden’s financial controls require an MLT signer on every check,
# and one of MLT’s signers signed it.
# The answer should be yes.

# METADATA
# title: "Signed by the garden Treasurer and MLT’s Treasurer, where MLT requires one of its own"
# custom:
#   example:
#     id: "tightened-ok"
#     title: "Signed by the garden Treasurer and MLT’s Treasurer,
#       where MLT requires one of its own"
#     facts:
#       "authorized-signatures": 2
#       "sponsor-signer-required": true
#       "sponsor-signed": true
#     expect: {allow: true}
test_tightened_ok if {
	answer := policy.decision with input as {"facts": {
		"authorized-signatures": 2,
		"sponsor-signer-required": true,
		"sponsor-signed": true,
	}}
	answer.allow == true
}

# What it allows in "Signed by the garden’s Chair and Treasurer",
# nothing these documents follow refuses outright in the standard it answers.
test_garden_pair_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"authorized-signatures": 2,
		"sponsor-signer-required": false,
		"sponsor-signed": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Signed by the garden Treasurer and MLT’s Treasurer,
# where MLT requires one of its own", nothing these documents follow refuses
# outright in the standard it answers.
test_tightened_ok_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"authorized-signatures": 2,
		"sponsor-signer-required": true,
		"sponsor-signed": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Signed by the Treasurer alone",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_one_signature_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"authorized-signatures": 1,
		"sponsor-signer-required": false,
		"sponsor-signed": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Signed by two garden signers,
# where MLT requires one of its own", the standard it answers still refuses,
# whatever an organization that follows these documents adds.
test_tightened_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"authorized-signatures": 2,
		"sponsor-signer-required": true,
		"sponsor-signed": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Signed by the Treasurer alone",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_one_signature_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"authorized-signatures": 1,
		"sponsor-signer-required": false,
		"sponsor-signed": false,
		"clause": "finances.fairgarden.org/policies/check-signing",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Signed by two garden signers,
# where MLT requires one of its own", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_tightened_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"authorized-signatures": 2,
		"sponsor-signer-required": true,
		"sponsor-signed": false,
		"clause": "finances.fairgarden.org/policies/check-signing",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["signing-a-check"].decision`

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
