# The examples of A garden’s financial reporting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-gardens-financial-reporting_test"]

import data.handbook.mlt.policies["a-gardens-financial-reporting"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Every summary, the budget, and the petty cash log sent
# It sent MLT its quarterly financial summaries, it gave MLT its annual budget,
# it keeps petty cash, and it shared its petty cash records at least quarterly.
# The answer should be yes.

# METADATA
# title: "Every summary, the budget, and the petty cash log sent"
# custom:
#   example:
#     id: "all-well"
#     title: "Every summary, the budget, and the petty cash log sent"
#     facts:
#       "quarterly-summaries-sent": true
#       "annual-budget-sent": true
#       "keeps-petty-cash": true
#       "petty-cash-shared": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"quarterly-summaries-sent": true,
		"annual-budget-sent": true,
		"keeps-petty-cash": true,
		"petty-cash-shared": true,
	}}
	answer.allow == true
}

# Example: No summary for the spring
# A quarterly summary is missing, it gave MLT its annual budget,
# it keeps petty cash, and it shared its petty cash records at least quarterly.
# The answer should be no, because of (a).

# METADATA
# title: "No summary for the spring"
# custom:
#   example:
#     id: "not-quarterly"
#     title: "No summary for the spring"
#     facts:
#       "quarterly-summaries-sent": false
#       "annual-budget-sent": true
#       "keeps-petty-cash": true
#       "petty-cash-shared": true
#     expect: {allow: false, because: ["quarterly"]}
test_not_quarterly if {
	answer := policy.decision with input as {"facts": {
		"quarterly-summaries-sent": false,
		"annual-budget-sent": true,
		"keeps-petty-cash": true,
		"petty-cash-shared": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"quarterly"}
}

# Example: No budget this year
# It sent MLT its quarterly financial summaries, it has given MLT no annual
# budget, it keeps petty cash, and it shared its petty cash records at
# least quarterly.
# The answer should be no, because of (b).

# METADATA
# title: "No budget this year"
# custom:
#   example:
#     id: "not-budget"
#     title: "No budget this year"
#     facts:
#       "quarterly-summaries-sent": true
#       "annual-budget-sent": false
#       "keeps-petty-cash": true
#       "petty-cash-shared": true
#     expect: {allow: false, because: ["budget"]}
test_not_budget if {
	answer := policy.decision with input as {"facts": {
		"quarterly-summaries-sent": true,
		"annual-budget-sent": false,
		"keeps-petty-cash": true,
		"petty-cash-shared": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"budget"}
}

# Example: Petty cash spent, no log sent
# It sent MLT its quarterly financial summaries, it gave MLT its annual budget,
# it keeps petty cash, and it has not shared its petty cash records.
# The answer should be no, because of (c).

# METADATA
# title: "Petty cash spent, no log sent"
# custom:
#   example:
#     id: "not-petty-cash"
#     title: "Petty cash spent, no log sent"
#     facts:
#       "quarterly-summaries-sent": true
#       "annual-budget-sent": true
#       "keeps-petty-cash": true
#       "petty-cash-shared": false
#     expect: {allow: false, because: ["petty-cash"]}
test_not_petty_cash if {
	answer := policy.decision with input as {"facts": {
		"quarterly-summaries-sent": true,
		"annual-budget-sent": true,
		"keeps-petty-cash": true,
		"petty-cash-shared": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"petty-cash"}
}

# What it refuses in "No summary for the spring",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_quarterly_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"quarterly-summaries-sent": false,
		"annual-budget-sent": true,
		"keeps-petty-cash": true,
		"petty-cash-shared": true,
		"clause": "a-gardens-financial-reporting",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "No budget this year", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_budget_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"quarterly-summaries-sent": true,
		"annual-budget-sent": false,
		"keeps-petty-cash": true,
		"petty-cash-shared": true,
		"clause": "a-gardens-financial-reporting",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Petty cash spent, no log sent",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_petty_cash_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"quarterly-summaries-sent": true,
		"annual-budget-sent": true,
		"keeps-petty-cash": true,
		"petty-cash-shared": false,
		"clause": "a-gardens-financial-reporting",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
