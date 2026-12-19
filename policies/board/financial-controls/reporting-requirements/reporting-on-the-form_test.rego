# The examples of Reporting on the form, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["reporting-on-the-form_test"]

import data.handbook.mlt.policies["reporting-on-the-form"] as policy
import rego.v1

# Example: Quarterly summaries and the budget on time
# It sends quarterly financial summaries and its annual budget is in by the date
# the form gives.
# The answer should be yes.

# METADATA
# title: "Quarterly summaries and the budget on time"
# custom:
#   example:
#     id: "all-well"
#     title: "Quarterly summaries and the budget on time"
#     facts: {"quarterly-summaries": true, "budget-on-time": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"quarterly-summaries": true, "budget-on-time": true}}
	answer.allow == true
}

# Example: No summaries
# It sends none and its annual budget is in by the date the form gives.
# The answer should be no, because of (a).

# METADATA
# title: "No summaries"
# custom:
#   example:
#     id: "not-quarterly-summaries"
#     title: "No summaries"
#     facts: {"quarterly-summaries": false, "budget-on-time": true}
#     expect: {allow: false, because: ["quarterly-summaries"]}
test_not_quarterly_summaries if {
	answer := policy.decision with input as {"facts": {"quarterly-summaries": false, "budget-on-time": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"quarterly-summaries"}
}

# Example: A late budget
# It sends quarterly financial summaries and its budget is late.
# The answer should be no, because of (b).

# METADATA
# title: "A late budget"
# custom:
#   example:
#     id: "not-budget-on-time"
#     title: "A late budget"
#     facts: {"quarterly-summaries": true, "budget-on-time": false}
#     expect: {allow: false, because: ["budget-on-time"]}
test_not_budget_on_time if {
	answer := policy.decision with input as {"facts": {"quarterly-summaries": true, "budget-on-time": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"budget-on-time"}
}
