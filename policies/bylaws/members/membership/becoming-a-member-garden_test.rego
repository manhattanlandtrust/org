# The examples of Becoming a Member Garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["becoming-a-member-garden_test"]

import data.handbook.mlt.policies["becoming-a-member-garden"] as policy
import rego.v1

# Example: A garden on MLT land whose group has signed its license
# It is a community garden, park, playground or other open space run by a
# volunteer neighborhood group or another nonprofit, MLT owns its land,
# and its group has signed the Garden License Agreement.
# The answer should be yes.

# METADATA
# title: "A garden on MLT land whose group has signed its license"
# custom:
#   example:
#     id: "licensed"
#     title: "A garden on MLT land whose group has signed its license"
#     facts:
#       "is-organization": true
#       "runs-a-space": true
#       "agreement-signed": true
#     expect: {allow: true}
test_licensed if {
	answer := policy.decision with input as {"facts": {
		"is-organization": true,
		"runs-a-space": true,
		"agreement-signed": true,
	}}
	answer.allow == true
}

# Example: A garden on city land
# It is a community garden, park, playground or other open space run by a
# volunteer neighborhood group or another nonprofit, MLT does not own its land,
# and its group has signed the Garden License Agreement.
# The answer should be no, because of (b).

# METADATA
# title: "A garden on city land"
# custom:
#   example:
#     id: "city-land"
#     title: "A garden on city land"
#     facts:
#       "is-organization": true
#       "runs-a-space": false
#       "agreement-signed": true
#     expect: {allow: false, because: ["mlt-land"]}
test_city_land if {
	answer := policy.decision with input as {"facts": {
		"is-organization": true,
		"runs-a-space": false,
		"agreement-signed": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"mlt-land"}
}

# Example: A group that has not signed its license yet
# It is a community garden, park, playground or other open space run by a
# volunteer neighborhood group or another nonprofit, MLT owns its land,
# and its group has not signed the Garden License Agreement.
# The answer should be no, because of (c).

# METADATA
# title: "A group that has not signed its license yet"
# custom:
#   example:
#     id: "unsigned"
#     title: "A group that has not signed its license yet"
#     facts:
#       "is-organization": true
#       "runs-a-space": true
#       "agreement-signed": false
#     expect: {allow: false, because: ["licensed"]}
test_unsigned if {
	answer := policy.decision with input as {"facts": {
		"is-organization": true,
		"runs-a-space": true,
		"agreement-signed": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"licensed"}
}
