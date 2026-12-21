# The examples of An interested person, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["an-interested-person_test"]

import data.handbook.mlt.policies["an-interested-person"] as policy
import data.org.fairgarden.procedure.policies["interested-persons"] as standard
import rego.v1

# Example: A Director with no stake in it
# They are a Director, a principal officer, or on a committee with the Board’s
# powers, they have no financial interest in it, and they are not related to an
# elected official.
# The answer should be yes.

# METADATA
# title: "A Director with no stake in it"
# custom:
#   example:
#     id: "all-well"
#     title: "A Director with no stake in it"
#     facts:
#       "holds-a-governing-role": true
#       "financial-interest": false
#       "family-of-an-official": false
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"holds-a-governing-role": true,
		"financial-interest": false,
		"family-of-an-official": false,
	}}
	answer.allow == true
}

# Example: A Director whose firm would get the contract
# They are a Director, a principal officer, or on a committee with the Board’s
# powers, they have a financial interest in what is decided,
# and they are not related to an elected official.
# The answer should be no, because of (a).

# METADATA
# title: "A Director whose firm would get the contract"
# custom:
#   example:
#     id: "not-no-interest"
#     title: "A Director whose firm would get the contract"
#     facts:
#       "holds-a-governing-role": true
#       "financial-interest": true
#       "family-of-an-official": false
#     expect: {allow: false, because: ["no-interest"]}
test_not_no_interest if {
	answer := policy.decision with input as {"facts": {
		"holds-a-governing-role": true,
		"financial-interest": true,
		"family-of-an-official": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-interest"}
}

# Example: A Director married to a council member’s aide
# They are a Director, a principal officer, or on a committee with the Board’s
# powers, they have no financial interest in it, and they are married
# or related to a New York City elected official or their employee.
# The answer should be no, because of (b).

# METADATA
# title: "A Director married to a council member’s aide"
# custom:
#   example:
#     id: "not-no-official"
#     title: "A Director married to a council member’s aide"
#     facts:
#       "holds-a-governing-role": true
#       "financial-interest": false
#       "family-of-an-official": true
#     expect: {allow: false, because: ["no-official"]}
test_not_no_official if {
	answer := policy.decision with input as {"facts": {
		"holds-a-governing-role": true,
		"financial-interest": false,
		"family-of-an-official": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-official"}
}

# What it allows in "A Director with no stake in it",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"holds-a-governing-role": true,
		"financial-interest": false,
		"family-of-an-official": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["an-interested-person"].decision`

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
