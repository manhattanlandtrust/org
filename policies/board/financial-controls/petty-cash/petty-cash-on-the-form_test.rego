# The examples of Petty cash on the form, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["petty-cash-on-the-form_test"]

import data.handbook.mlt.policies["petty-cash-on-the-form"] as policy
import rego.v1

# Example: Approved, with a custodian who signed
# The form approves it, up to its maximum and its custodian signed the Petty
# Cash Custodian Acknowledgment.
# The answer should be yes.

# METADATA
# title: "Approved, with a custodian who signed"
# custom:
#   example:
#     id: "all-well"
#     title: "Approved, with a custodian who signed"
#     facts: {approved: true, "custodian-signed": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"approved": true, "custodian-signed": true}}
	answer.allow == true
}

# Example: Not approved
# The form does not approve it and its custodian signed the Petty Cash
# Custodian Acknowledgment.
# The answer should be no, because of (a).

# METADATA
# title: "Not approved"
# custom:
#   example:
#     id: "not-approved"
#     title: "Not approved"
#     facts: {approved: false, "custodian-signed": true}
#     expect: {allow: false, because: ["approved"]}
test_not_approved if {
	answer := policy.decision with input as {"facts": {"approved": false, "custodian-signed": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# Example: A custodian who never signed
# The form approves it, up to its maximum and its custodian has not signed.
# The answer should be no, because of (b).

# METADATA
# title: "A custodian who never signed"
# custom:
#   example:
#     id: "not-custodian-signed"
#     title: "A custodian who never signed"
#     facts: {approved: true, "custodian-signed": false}
#     expect: {allow: false, because: ["custodian-signed"]}
test_not_custodian_signed if {
	answer := policy.decision with input as {"facts": {"approved": true, "custodian-signed": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"custodian-signed"}
}
