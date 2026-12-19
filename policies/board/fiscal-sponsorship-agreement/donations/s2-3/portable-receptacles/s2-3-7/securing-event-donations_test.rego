# The examples of Securing donations after an event, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["securing-event-donations_test"]

import data.handbook.mlt.policies["securing-event-donations"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Locked away that night, deposited the next week
# It was secured promptly after the event and the time between the event
# and depositing it in the designated MLT account is 10 days.
# The answer should be yes.

# METADATA
# title: "Locked away that night, deposited the next week"
# custom:
#   example:
#     id: "all-well"
#     title: "Locked away that night, deposited the next week"
#     facts: {secured: true, "days-since-collected": 10}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"secured": true, "days-since-collected": 10}}
	answer.allow == true
}

# Example: Taken home in a bag
# It was not secured after the event and the time between the event
# and depositing it in the designated MLT account is 10 days.
# The answer should be no, because of (a).

# METADATA
# title: "Taken home in a bag"
# custom:
#   example:
#     id: "not-secured"
#     title: "Taken home in a bag"
#     facts: {secured: false, "days-since-collected": 10}
#     expect: {allow: false, because: ["secured"]}
test_not_secured if {
	answer := policy.decision with input as {"facts": {"secured": false, "days-since-collected": 10}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"secured"}
}

# Example: Deposited seven weeks later
# It was secured promptly after the event and the time between the event
# and depositing it in the designated MLT account is 50 days.
# The answer should be no, because of (b).

# METADATA
# title: "Deposited seven weeks later"
# custom:
#   example:
#     id: "not-in-time"
#     title: "Deposited seven weeks later"
#     facts: {secured: true, "days-since-collected": 50}
#     expect: {allow: false, because: ["in-time"]}
test_not_in_time if {
	answer := policy.decision with input as {"facts": {"secured": true, "days-since-collected": 50}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-time"}
}

# What it refuses in "Taken home in a bag", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_secured_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"secured": false,
		"days-since-collected": 10,
		"clause": "securing-event-donations",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Deposited seven weeks later",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_in_time_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"secured": true,
		"days-since-collected": 50,
		"clause": "securing-event-donations",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
