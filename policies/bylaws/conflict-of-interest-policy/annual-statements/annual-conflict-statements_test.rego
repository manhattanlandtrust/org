# The examples of Annual conflict of interest statements, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["annual-conflict-statements_test"]

import data.handbook.mlt.policies["annual-conflict-statements"] as policy
import data.org.fairgarden.procedure.policies["annual-disclosures"] as standard
import rego.v1

# Example: A signed statement with all four
# It says they received the conflict of interest policy,
# it says they read and understand it, it says they agree to comply with it,
# and it says they understand MLT must engage mostly in its tax-exempt purposes
# to keep its exemption.
# The answer should be yes.

# METADATA
# title: "A signed statement with all four"
# custom:
#   example:
#     id: "all-well"
#     title: "A signed statement with all four"
#     facts:
#       "received-policy": true
#       "read-policy": true
#       "agreed-to-comply": true
#       "understands-charitable-purpose": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"received-policy": true,
		"read-policy": true,
		"agreed-to-comply": true,
		"understands-charitable-purpose": true,
	}}
	answer.allow == true
}

# Example: It leaves out receiving the policy
# It does not say they received the policy, it says they read and understand it,
# it says they agree to comply with it, and it says they understand MLT must
# engage mostly in its tax-exempt purposes to keep its exemption.
# The answer should be no, because of (a).

# METADATA
# title: "It leaves out receiving the policy"
# custom:
#   example:
#     id: "not-received"
#     title: "It leaves out receiving the policy"
#     facts:
#       "received-policy": false
#       "read-policy": true
#       "agreed-to-comply": true
#       "understands-charitable-purpose": true
#     expect: {allow: false, because: ["received"]}
test_not_received if {
	answer := policy.decision with input as {"facts": {
		"received-policy": false,
		"read-policy": true,
		"agreed-to-comply": true,
		"understands-charitable-purpose": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"received"}
}

# Example: It leaves out reading it
# It says they received the conflict of interest policy,
# it does not say they read it, it says they agree to comply with it,
# and it says they understand MLT must engage mostly in its tax-exempt purposes
# to keep its exemption.
# The answer should be no, because of (b).

# METADATA
# title: "It leaves out reading it"
# custom:
#   example:
#     id: "not-read"
#     title: "It leaves out reading it"
#     facts:
#       "received-policy": true
#       "read-policy": false
#       "agreed-to-comply": true
#       "understands-charitable-purpose": true
#     expect: {allow: false, because: ["read"]}
test_not_read if {
	answer := policy.decision with input as {"facts": {
		"received-policy": true,
		"read-policy": false,
		"agreed-to-comply": true,
		"understands-charitable-purpose": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"read"}
}

# Example: It leaves out agreeing to comply
# It says they received the conflict of interest policy,
# it says they read and understand it, it does not say they agree to comply,
# and it says they understand MLT must engage mostly in its tax-exempt purposes
# to keep its exemption.
# The answer should be no, because of (c).

# METADATA
# title: "It leaves out agreeing to comply"
# custom:
#   example:
#     id: "not-comply"
#     title: "It leaves out agreeing to comply"
#     facts:
#       "received-policy": true
#       "read-policy": true
#       "agreed-to-comply": false
#       "understands-charitable-purpose": true
#     expect: {allow: false, because: ["comply"]}
test_not_comply if {
	answer := policy.decision with input as {"facts": {
		"received-policy": true,
		"read-policy": true,
		"agreed-to-comply": false,
		"understands-charitable-purpose": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"comply"}
}

# Example: It leaves out the charitable purpose
# It says they received the conflict of interest policy,
# it says they read and understand it, it says they agree to comply with it,
# and it does not say they understand MLT’s charitable purpose.
# The answer should be no, because of (d).

# METADATA
# title: "It leaves out the charitable purpose"
# custom:
#   example:
#     id: "not-purpose"
#     title: "It leaves out the charitable purpose"
#     facts:
#       "received-policy": true
#       "read-policy": true
#       "agreed-to-comply": true
#       "understands-charitable-purpose": false
#     expect: {allow: false, because: ["purpose"]}
test_not_purpose if {
	answer := policy.decision with input as {"facts": {
		"received-policy": true,
		"read-policy": true,
		"agreed-to-comply": true,
		"understands-charitable-purpose": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"purpose"}
}

# What it allows in "A signed statement with all four",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"received-policy": true,
		"read-policy": true,
		"agreed-to-comply": true,
		"understands-charitable-purpose": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["annual-conflict-statements"].decision`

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
