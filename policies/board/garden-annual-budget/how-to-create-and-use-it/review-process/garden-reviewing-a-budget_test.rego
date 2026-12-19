# The examples of Reviewing a draft budget, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-reviewing-a-budget_test"]

import data.handbook.mlt.policies["garden-reviewing-a-budget"] as policy
import rego.v1

# Example: Checked against last year’s reports
# Past financial reports were reviewed for it and its spending supports the
# garden’s mission, within limits.
# The answer should be yes.

# METADATA
# title: "Checked against last year’s reports"
# custom:
#   example:
#     id: "all-well"
#     title: "Checked against last year’s reports"
#     facts: {"past-reports-reviewed": true, "supports-mission": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"past-reports-reviewed": true, "supports-mission": true}}
	answer.allow == true
}

# Example: Nobody checked last year
# Nobody looked at past reports and its spending supports the garden’s mission,
# within limits.
# The answer should be no, because of (a).

# METADATA
# title: "Nobody checked last year"
# custom:
#   example:
#     id: "not-past-reports-reviewed"
#     title: "Nobody checked last year"
#     facts: {"past-reports-reviewed": false, "supports-mission": true}
#     expect: {allow: false, because: ["past-reports-reviewed"]}
test_not_past_reports_reviewed if {
	answer := policy.decision with input as {"facts": {"past-reports-reviewed": false, "supports-mission": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"past-reports-reviewed"}
}

# Example: A trip abroad
# Past financial reports were reviewed for it and some spending is outside the
# mission or limits.
# The answer should be no, because of (b).

# METADATA
# title: "A trip abroad"
# custom:
#   example:
#     id: "not-supports-mission"
#     title: "A trip abroad"
#     facts: {"past-reports-reviewed": true, "supports-mission": false}
#     expect: {allow: false, because: ["supports-mission"]}
test_not_supports_mission if {
	answer := policy.decision with input as {"facts": {"past-reports-reviewed": true, "supports-mission": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"supports-mission"}
}
