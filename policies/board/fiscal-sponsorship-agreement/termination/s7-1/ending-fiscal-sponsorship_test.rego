# The examples of Ending fiscal sponsorship, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["ending-fiscal-sponsorship_test"]

import data.handbook.mlt.policies["ending-fiscal-sponsorship"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import data.org.fairgarden.finances.policies["sponsorship-ending"] as standard
import rego.v1

# Example: A letter 120 days ahead
# The time between the written notice and the end is 120 days
# and the notice was in writing.
# The answer should be yes.

# METADATA
# title: "A letter 120 days ahead"
# custom:
#   example:
#     id: "four-months"
#     title: "A letter 120 days ahead"
#     facts: {"notice-days": 120, "in-writing": true}
#     expect: {allow: true}
test_four_months if {
	answer := policy.decision with input as {"facts": {"notice-days": 120, "in-writing": true}}
	answer.allow == true
}

# Example: A letter a month ahead
# The time between the written notice and the end is 30 days
# and the notice was in writing.
# The answer should be no, because of (a).

# METADATA
# title: "A letter a month ahead"
# custom:
#   example:
#     id: "a-month"
#     title: "A letter a month ahead"
#     facts: {"notice-days": 30, "in-writing": true}
#     expect: {allow: false, because: ["notice"]}
test_a_month if {
	answer := policy.decision with input as {"facts": {"notice-days": 30, "in-writing": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notice"}
}

# What it refuses in "A letter a month ahead", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_a_month_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"notice-days": 30, "in-writing": true}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A letter a month ahead", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_a_month_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"notice-days": 30,
		"in-writing": true,
		"clause": "finances.fairgarden.org/policies/sponsorship-ending",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
