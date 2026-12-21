# The examples of Filling an office, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["filling-an-office_test"]

import data.handbook.mlt.policies["filling-an-office"] as policy
import data.org.fairgarden.membership.policies["office-vacancies"] as standard
import rego.v1

# Example: Eight of fifteen Directors vote for them
# The number of Directors voting for them is 8 (53.3%)
# and the number of Directors on the entire Board is 15.
# The answer should be yes.

# METADATA
# title: "Eight of fifteen Directors vote for them"
# custom:
#   example:
#     id: "all-well"
#     title: "Eight of fifteen Directors vote for them"
#     facts: {"votes-for": 8, "entire-body": 15}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"votes-for": 8, "entire-body": 15}}
	answer.allow == true
}

# Example: Seven of fifteen
# The number of Directors voting for them is 7 (46.7%)
# and the number of Directors on the entire Board is 15.
# The answer should be no.

# METADATA
# title: "Seven of fifteen"
# custom:
#   example:
#     id: "not-majority"
#     title: "Seven of fifteen"
#     facts: {"votes-for": 7, "entire-body": 15}
#     expect: {allow: false, because: ["majority"]}
test_not_majority if {
	answer := policy.decision with input as {"facts": {"votes-for": 7, "entire-body": 15}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# What it allows in "Eight of fifteen Directors vote for them",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"votes-for": 8, "entire-body": 15}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["filling-an-office"].decision`

# Whether an answer beneath this one, of an organization these documents follow,
# refuses outright: for what it was told, and not for what it was not.
refused_beneath(answer) if {
	some mine in answer.by
	mine.by == own
	some other in answer.by
	other.layer < mine.layer
	other.decision.allow == false
	not lacking(other)
}

# Whether an answer wants facts it was not told.
lacking(other) if count(other.decision.missing) > 0
