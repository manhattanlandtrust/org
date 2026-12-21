# The examples of Becoming a Member Garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["becoming-a-member-garden_test"]

import data.handbook.mlt.policies["becoming-a-member-garden"] as policy
import data.org.fairgarden.membership.policies.joining as standard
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

# What it allows in "A garden on MLT land whose group has signed its license",
# nothing these documents follow refuses outright in the standard it answers.
test_licensed_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"is-organization": true,
		"runs-a-space": true,
		"agreement-signed": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["becoming-a-member-garden"].decision`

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
