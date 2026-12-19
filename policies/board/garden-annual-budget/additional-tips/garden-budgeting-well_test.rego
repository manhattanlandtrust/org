# The examples of Budgeting well, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["garden-budgeting-well_test"]

import data.handbook.mlt.policies["garden-budgeting-well"] as policy
import rego.v1

# Example: Many members, a reserve, notes kept
# Several members took part, it has a contingency reserve,
# and its decisions are documented.
# The answer should be yes.

# METADATA
# title: "Many members, a reserve, notes kept"
# custom:
#   example:
#     id: "all-well"
#     title: "Many members, a reserve, notes kept"
#     facts:
#       "stakeholders-involved": true
#       contingency: true
#       "decisions-documented": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"stakeholders-involved": true,
		"contingency": true,
		"decisions-documented": true,
	}}
	answer.allow == true
}

# Example: One person’s budget
# One person did it alone, it has a contingency reserve,
# and its decisions are documented.
# The answer should be no, because of (a).

# METADATA
# title: "One person’s budget"
# custom:
#   example:
#     id: "not-stakeholders-involved"
#     title: "One person’s budget"
#     facts:
#       "stakeholders-involved": false
#       contingency: true
#       "decisions-documented": true
#     expect: {allow: false, because: ["stakeholders-involved"]}
test_not_stakeholders_involved if {
	answer := policy.decision with input as {"facts": {
		"stakeholders-involved": false,
		"contingency": true,
		"decisions-documented": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"stakeholders-involved"}
}

# Example: No reserve
# Several members took part, it has no reserve, and its decisions
# are documented.
# The answer should be no, because of (b).

# METADATA
# title: "No reserve"
# custom:
#   example:
#     id: "not-contingency"
#     title: "No reserve"
#     facts:
#       "stakeholders-involved": true
#       contingency: false
#       "decisions-documented": true
#     expect: {allow: false, because: ["contingency"]}
test_not_contingency if {
	answer := policy.decision with input as {"facts": {
		"stakeholders-involved": true,
		"contingency": false,
		"decisions-documented": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"contingency"}
}

# Example: No notes
# Several members took part, it has a contingency reserve,
# and nothing is written down.
# The answer should be no, because of (c).

# METADATA
# title: "No notes"
# custom:
#   example:
#     id: "not-decisions-documented"
#     title: "No notes"
#     facts:
#       "stakeholders-involved": true
#       contingency: true
#       "decisions-documented": false
#     expect: {allow: false, because: ["decisions-documented"]}
test_not_decisions_documented if {
	answer := policy.decision with input as {"facts": {
		"stakeholders-involved": true,
		"contingency": true,
		"decisions-documented": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"decisions-documented"}
}
