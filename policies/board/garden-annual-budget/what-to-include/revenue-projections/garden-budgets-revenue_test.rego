# The examples of A budget’s revenue, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["garden-budgets-revenue_test"]

import data.handbook.mlt.policies["garden-budgets-revenue"] as policy
import rego.v1

# Example: Every source, from last year’s figures
# They list every expected source of income and they are estimated from past
# years or realistic projections.
# The answer should be yes.

# METADATA
# title: "Every source, from last year’s figures"
# custom:
#   example:
#     id: "all-well"
#     title: "Every source, from last year’s figures"
#     facts: {"all-sources": true, grounded: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"all-sources": true, "grounded": true}}
	answer.allow == true
}

# Example: The grant left out
# A source is left out and they are estimated from past years
# or realistic projections.
# The answer should be no, because of (a).

# METADATA
# title: "The grant left out"
# custom:
#   example:
#     id: "not-all-sources"
#     title: "The grant left out"
#     facts: {"all-sources": false, grounded: true}
#     expect: {allow: false, because: ["all-sources"]}
test_not_all_sources if {
	answer := policy.decision with input as {"facts": {"all-sources": false, "grounded": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"all-sources"}
}

# Example: Numbers made up
# They list every expected source of income and they are guesses.
# The answer should be no, because of (b).

# METADATA
# title: "Numbers made up"
# custom:
#   example:
#     id: "not-grounded"
#     title: "Numbers made up"
#     facts: {"all-sources": true, grounded: false}
#     expect: {allow: false, because: ["grounded"]}
test_not_grounded if {
	answer := policy.decision with input as {"facts": {"all-sources": true, "grounded": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"grounded"}
}
