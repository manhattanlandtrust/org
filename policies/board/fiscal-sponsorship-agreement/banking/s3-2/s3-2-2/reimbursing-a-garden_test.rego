# The examples of Reimbursing a garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["reimbursing-a-garden_test"]

import data.handbook.mlt.policies["reimbursing-a-garden"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Approved soil, with the receipt
# It was approved as § 6.3 says and the garden gave the receipts
# or documents asked for.
# The answer should be yes.

# METADATA
# title: "Approved soil, with the receipt"
# custom:
#   example:
#     id: "all-well"
#     title: "Approved soil, with the receipt"
#     facts: {approved: true, "receipts-given": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"approved": true, "receipts-given": true}}
	answer.allow == true
}

# Example: Bought first, asked after
# It was not approved and the garden gave the receipts or documents asked for.
# The answer should be no, because of (a).

# METADATA
# title: "Bought first, asked after"
# custom:
#   example:
#     id: "not-approved"
#     title: "Bought first, asked after"
#     facts: {approved: false, "receipts-given": true}
#     expect: {allow: false, because: ["approved"]}
test_not_approved if {
	answer := policy.decision with input as {"facts": {"approved": false, "receipts-given": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# Example: No receipt
# It was approved as § 6.3 says and the receipts are missing.
# The answer should be no, because of (b).

# METADATA
# title: "No receipt"
# custom:
#   example:
#     id: "not-receipts"
#     title: "No receipt"
#     facts: {approved: true, "receipts-given": false}
#     expect: {allow: false, because: ["receipts"]}
test_not_receipts if {
	answer := policy.decision with input as {"facts": {"approved": true, "receipts-given": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"receipts"}
}

# What it refuses in "Bought first, asked after",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_approved_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"approved": false,
		"receipts-given": true,
		"clause": "reimbursing-a-garden",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "No receipt", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_receipts_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"approved": true,
		"receipts-given": false,
		"clause": "reimbursing-a-garden",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
