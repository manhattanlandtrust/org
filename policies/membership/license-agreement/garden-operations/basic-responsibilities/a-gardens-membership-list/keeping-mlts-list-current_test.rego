# The examples of Keeping MLT’s list of gardeners current, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["keeping-mlts-list-current_test"]

import data.handbook.mlt.policies["keeping-mlts-list-current"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: This year’s list sent when the Board asked, and a new address since
# It gave the Secretary this year’s membership list,
# if the Board asked for it and it told the Secretary of any change since.
# The answer should be yes.

# METADATA
# title: "This year’s list sent when the Board asked, and a new address since"
# custom:
#   example:
#     id: "all-well"
#     title: "This year’s list sent when the Board asked,
#       and a new address since"
#     facts: {"list-given": true, "changes-told": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"list-given": true, "changes-told": true}}
	answer.allow == true
}

# Example: Asked for in March, and never sent
# The Board asked for this year’s list, and it gave none
# and it told the Secretary of any change since.
# The answer should be no, because of (a).

# METADATA
# title: "Asked for in March, and never sent"
# custom:
#   example:
#     id: "not-list-given"
#     title: "Asked for in March, and never sent"
#     facts: {"list-given": false, "changes-told": true}
#     expect: {allow: false, because: ["list-given"]}
test_not_list_given if {
	answer := policy.decision with input as {"facts": {"list-given": false, "changes-told": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"list-given"}
}

# Example: Three new gardeners MLT has not heard of
# It gave the Secretary this year’s membership list,
# if the Board asked for it and the list changed, and it told nobody.
# The answer should be no, because of (b).

# METADATA
# title: "Three new gardeners MLT has not heard of"
# custom:
#   example:
#     id: "not-changes-told"
#     title: "Three new gardeners MLT has not heard of"
#     facts: {"list-given": true, "changes-told": false}
#     expect: {allow: false, because: ["changes-told"]}
test_not_changes_told if {
	answer := policy.decision with input as {"facts": {"list-given": true, "changes-told": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"changes-told"}
}

# What it refuses in "Asked for in March, and never sent",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_list_given_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"list-given": false,
		"changes-told": true,
		"clause": "keeping-mlts-list-current",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Three new gardeners MLT has not heard of",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_changes_told_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"list-given": true,
		"changes-told": false,
		"clause": "keeping-mlts-list-current",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
