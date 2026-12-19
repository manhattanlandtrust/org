# The examples of Renewing a license, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["renewing-a-license_test"]

import data.handbook.mlt.policies["renewing-a-license"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.membership.policies.renewal as standard
import rego.v1

# Example: Sent two and a half months ahead
# The time between sending the new license and the old one ending is 75 days.
# The answer should be yes.

# METADATA
# title: "Sent two and a half months ahead"
# custom:
#   example:
#     id: "all-well"
#     title: "Sent two and a half months ahead"
#     facts: {"days-before-expiry": 75}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"days-before-expiry": 75}}
	answer.allow == true
}

# Example: Sent a month ahead
# The time between sending the new license and the old one ending is 30 days.
# The answer should be no.

# METADATA
# title: "Sent a month ahead"
# custom:
#   example:
#     id: "not-sixty-days"
#     title: "Sent a month ahead"
#     facts: {"days-before-expiry": 30}
#     expect: {allow: false, because: ["sixty-days"]}
test_not_sixty_days if {
	answer := policy.decision with input as {"facts": {"days-before-expiry": 30}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"sixty-days"}
}

# What it refuses in "Sent a month ahead", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_not_sixty_days_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"days-before-expiry": 30}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Sent a month ahead", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_sixty_days_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"days-before-expiry": 30,
		"clause": "membership.fairgarden.org/policies/renewal",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
