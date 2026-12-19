# The examples of Sending a notice, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["sending-a-notice_test"]

import data.handbook.mlt.policies["sending-a-notice"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A termination notice, certified, to the contacts
# It is about violations, cure periods or termination,
# it went by certified mail, return receipt, and it went to the contact persons
# and addresses listed.
# The answer should be yes.

# METADATA
# title: "A termination notice, certified, to the contacts"
# custom:
#   example:
#     id: "all-well"
#     title: "A termination notice, certified, to the contacts"
#     facts:
#       "about-violations-or-termination": true
#       "certified-mail": true
#       "to-the-contact-persons": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"about-violations-or-termination": true,
		"certified-mail": true,
		"to-the-contact-persons": true,
	}}
	answer.allow == true
}

# Example: A termination by email
# It is about violations, cure periods or termination,
# it did not go by certified mail, and it went to the contact persons
# and addresses listed.
# The answer should be no, because of (a).

# METADATA
# title: "A termination by email"
# custom:
#   example:
#     id: "not-certified"
#     title: "A termination by email"
#     facts:
#       "about-violations-or-termination": true
#       "certified-mail": false
#       "to-the-contact-persons": true
#     expect: {allow: false, because: ["certified"]}
test_not_certified if {
	answer := policy.decision with input as {"facts": {
		"about-violations-or-termination": true,
		"certified-mail": false,
		"to-the-contact-persons": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"certified"}
}

# Example: Sent to a former chair
# It is about violations, cure periods or termination,
# it went by certified mail, return receipt, and it went to someone else.
# The answer should be no, because of (b).

# METADATA
# title: "Sent to a former chair"
# custom:
#   example:
#     id: "not-contacts"
#     title: "Sent to a former chair"
#     facts:
#       "about-violations-or-termination": true
#       "certified-mail": true
#       "to-the-contact-persons": false
#     expect: {allow: false, because: ["contacts"]}
test_not_contacts if {
	answer := policy.decision with input as {"facts": {
		"about-violations-or-termination": true,
		"certified-mail": true,
		"to-the-contact-persons": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"contacts"}
}

# What it refuses in "A termination by email", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_certified_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"about-violations-or-termination": true,
		"certified-mail": false,
		"to-the-contact-persons": true,
		"clause": "sending-a-notice",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Sent to a former chair", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_contacts_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"about-violations-or-termination": true,
		"certified-mail": true,
		"to-the-contact-persons": false,
		"clause": "sending-a-notice",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
