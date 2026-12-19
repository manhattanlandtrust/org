# The examples of After an approval, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["garden-after-an-approval_test"]

import data.handbook.mlt.policies["garden-after-an-approval"] as policy
import rego.v1

# Example: A bigger budget, approved again, with receipts
# The garden keeps its records of expenses, receipts or outcomes,
# its scope or cost changed significantly, and MLT approved the change.
# The answer should be yes.

# METADATA
# title: "A bigger budget, approved again, with receipts"
# custom:
#   example:
#     id: "all-well"
#     title: "A bigger budget, approved again, with receipts"
#     facts:
#       "records-kept": true
#       "changed-significantly": true
#       "approved-again": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"records-kept": true,
		"changed-significantly": true,
		"approved-again": true,
	}}
	answer.allow == true
}

# Example: No receipts kept
# The garden kept no records, its scope or cost changed significantly,
# and MLT approved the change.
# The answer should be no, because of (a).

# METADATA
# title: "No receipts kept"
# custom:
#   example:
#     id: "not-records"
#     title: "No receipts kept"
#     facts:
#       "records-kept": false
#       "changed-significantly": true
#       "approved-again": true
#     expect: {allow: false, because: ["records"]}
test_not_records if {
	answer := policy.decision with input as {"facts": {
		"records-kept": false,
		"changed-significantly": true,
		"approved-again": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"records"}
}

# Example: It doubled in cost without asking
# The garden keeps its records of expenses, receipts or outcomes,
# its scope or cost changed significantly, and MLT has not approved the change.
# The answer should be no, because of (b).

# METADATA
# title: "It doubled in cost without asking"
# custom:
#   example:
#     id: "not-again"
#     title: "It doubled in cost without asking"
#     facts:
#       "records-kept": true
#       "changed-significantly": true
#       "approved-again": false
#     expect: {allow: false, because: ["again"]}
test_not_again if {
	answer := policy.decision with input as {"facts": {
		"records-kept": true,
		"changed-significantly": true,
		"approved-again": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"again"}
}
