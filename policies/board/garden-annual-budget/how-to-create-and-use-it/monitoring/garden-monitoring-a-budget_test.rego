# The examples of Monitoring a budget, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["garden-monitoring-a-budget_test"]

import data.handbook.mlt.policies["garden-monitoring-a-budget"] as policy
import rego.v1

# Example: Tracked monthly, a change approved
# Spending and income are tracked against it and changes are documented
# and approved under the garden’s procedures.
# The answer should be yes.

# METADATA
# title: "Tracked monthly, a change approved"
# custom:
#   example:
#     id: "all-well"
#     title: "Tracked monthly, a change approved"
#     facts: {tracked: true, "changes-approved": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"tracked": true, "changes-approved": true}}
	answer.allow == true
}

# Example: Never looked at again
# Nobody tracks it and changes are documented and approved under the
# garden’s procedures.
# The answer should be no, because of (a).

# METADATA
# title: "Never looked at again"
# custom:
#   example:
#     id: "not-tracked"
#     title: "Never looked at again"
#     facts: {tracked: false, "changes-approved": true}
#     expect: {allow: false, because: ["tracked"]}
test_not_tracked if {
	answer := policy.decision with input as {"facts": {"tracked": false, "changes-approved": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"tracked"}
}

# Example: Quietly moved $500
# Spending and income are tracked against it and it was changed
# without approval.
# The answer should be no, because of (b).

# METADATA
# title: "Quietly moved $500"
# custom:
#   example:
#     id: "not-changes-approved"
#     title: "Quietly moved $500"
#     facts: {tracked: true, "changes-approved": false}
#     expect: {allow: false, because: ["changes-approved"]}
test_not_changes_approved if {
	answer := policy.decision with input as {"facts": {"tracked": true, "changes-approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"changes-approved"}
}
