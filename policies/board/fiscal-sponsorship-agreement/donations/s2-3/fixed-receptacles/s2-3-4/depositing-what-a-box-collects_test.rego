# The examples of Depositing what a box collects, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["depositing-what-a-box-collects_test"]

import data.handbook.mlt.policies["depositing-what-a-box-collects"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Deposited three weeks after it was collected
# The time between collecting it and depositing it in the designated MLT account
# is 20 days.
# The answer should be yes.

# METADATA
# title: "Deposited three weeks after it was collected"
# custom:
#   example:
#     id: "all-well"
#     title: "Deposited three weeks after it was collected"
#     facts: {"days-since-collected": 20}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"days-since-collected": 20}}
	answer.allow == true
}

# Example: Deposited two months later
# The time between collecting it and depositing it in the designated MLT account
# is 60 days.
# The answer should be no.

# METADATA
# title: "Deposited two months later"
# custom:
#   example:
#     id: "not-in-time"
#     title: "Deposited two months later"
#     facts: {"days-since-collected": 60}
#     expect: {allow: false, because: ["in-time"]}
test_not_in_time if {
	answer := policy.decision with input as {"facts": {"days-since-collected": 60}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-time"}
}

# What it refuses in "Deposited two months later",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_in_time_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"days-since-collected": 60,
		"clause": "depositing-what-a-box-collects",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
