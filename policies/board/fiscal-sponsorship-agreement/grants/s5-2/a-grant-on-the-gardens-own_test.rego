# The examples of A grant on the garden’s own, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-grant-on-the-gardens-own_test"]

import data.handbook.mlt.policies["a-grant-on-the-gardens-own"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A local grant that sponsors the garden directly, MLT told
# The funder allows a one-time fiscal sponsorship with the garden directly
# and the garden told MLT.
# The answer should be yes.

# METADATA
# title: "A local grant that sponsors the garden directly, MLT told"
# custom:
#   example:
#     id: "all-well"
#     title: "A local grant that sponsors the garden directly, MLT told"
#     facts: {"needs-501c3": false, "mlt-notified": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"needs-501c3": false, "mlt-notified": true}}
	answer.allow == true
}

# Example: A foundation grant for 501(c)(3)s only
# The grant needs MLT’s 501(c)(3) status and the garden told MLT.
# The answer should be no, because of (a).

# METADATA
# title: "A foundation grant for 501(c)(3)s only"
# custom:
#   example:
#     id: "not-direct"
#     title: "A foundation grant for 501(c)(3)s only"
#     facts: {"needs-501c3": true, "mlt-notified": true}
#     expect: {allow: false, because: ["direct"]}
test_not_direct if {
	answer := policy.decision with input as {"facts": {"needs-501c3": true, "mlt-notified": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"direct"}
}

# Example: Applied without telling MLT
# The funder allows a one-time fiscal sponsorship with the garden directly
# and the garden did not tell MLT.
# The answer should be no, because of (b).

# METADATA
# title: "Applied without telling MLT"
# custom:
#   example:
#     id: "not-notified"
#     title: "Applied without telling MLT"
#     facts: {"needs-501c3": false, "mlt-notified": false}
#     expect: {allow: false, because: ["notified"]}
test_not_notified if {
	answer := policy.decision with input as {"facts": {"needs-501c3": false, "mlt-notified": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notified"}
}

# What it refuses in "A foundation grant for 501(c)(3)s only",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_direct_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"needs-501c3": true,
		"mlt-notified": true,
		"clause": "a-grant-on-the-gardens-own",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Applied without telling MLT",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_notified_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"needs-501c3": false,
		"mlt-notified": false,
		"clause": "a-grant-on-the-gardens-own",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
