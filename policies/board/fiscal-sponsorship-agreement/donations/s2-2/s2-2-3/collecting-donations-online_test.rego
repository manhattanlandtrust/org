# The examples of Collecting donations online, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["collecting-donations-online_test"]

import data.handbook.mlt.policies["collecting-donations-online"] as policy
import data.org.fairgarden.donations.policies["online-platforms"] as standard
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Donations through a platform MLT listed for the garden
# MLT has approved that platform for the garden.
# The answer should be yes.

# METADATA
# title: "Donations through a platform MLT listed for the garden"
# custom:
#   example:
#     id: "approved"
#     title: "Donations through a platform MLT listed for the garden"
#     facts: {"platform-approved": true}
#     expect: {allow: true}
test_approved if {
	answer := policy.decision with input as {"facts": {"platform-approved": true}}
	answer.allow == true
}

# Example: A new crowdfunding page nobody asked MLT about
# MLT has not approved that platform for the garden.
# The answer should be no.

# METADATA
# title: "A new crowdfunding page nobody asked MLT about"
# custom:
#   example:
#     id: "new-page"
#     title: "A new crowdfunding page nobody asked MLT about"
#     facts: {"platform-approved": false}
#     expect: {allow: false, because: ["approved"]}
test_new_page if {
	answer := policy.decision with input as {"facts": {"platform-approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it allows in "Donations through a platform MLT listed for the garden",
# nothing these documents follow refuses outright in the standard it answers.
test_approved_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"platform-approved": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A new crowdfunding page nobody asked MLT about",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_new_page_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"platform-approved": false}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A new crowdfunding page nobody asked MLT about",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_new_page_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"platform-approved": false,
		"clause": "donations.fairgarden.org/policies/online-platforms",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["collecting-donations-online"].decision`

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
