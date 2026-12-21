# The examples of MLT’s books, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.mlt.tests["mlts-books_test"]

import data.handbook.mlt.policies["mlts-books"] as policy
import data.org.fairgarden.documents.policies.records as standard
import rego.v1

# Example: Everything is in the minute book
# They have the Certificate of Incorporation, they have these bylaws,
# they have every policy and rule the Members or the Board adopted,
# they have the minutes of every meeting of the Members,
# the Board and committees, and they have the names
# and contacts of each Director, Gardener, Representative and Alternate.
# The answer should be yes.

# METADATA
# title: "Everything is in the minute book"
# custom:
#   example:
#     id: "all-well"
#     title: "Everything is in the minute book"
#     facts:
#       "has-certificate": true
#       "has-bylaws": true
#       "has-policies": true
#       "has-minutes": true
#       "has-contact-lists": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"has-certificate": true,
		"has-bylaws": true,
		"has-policies": true,
		"has-minutes": true,
		"has-contact-lists": true,
	}}
	answer.allow == true
}

# Example: The certificate was lost
# The Certificate of Incorporation is missing, they have these bylaws,
# they have every policy and rule the Members or the Board adopted,
# they have the minutes of every meeting of the Members,
# the Board and committees, and they have the names
# and contacts of each Director, Gardener, Representative and Alternate.
# The answer should be no, because of (a).

# METADATA
# title: "The certificate was lost"
# custom:
#   example:
#     id: "not-certificate"
#     title: "The certificate was lost"
#     facts:
#       "has-certificate": false
#       "has-bylaws": true
#       "has-policies": true
#       "has-minutes": true
#       "has-contact-lists": true
#     expect: {allow: false, because: ["certificate"]}
test_not_certificate if {
	answer := policy.decision with input as {"facts": {
		"has-certificate": false,
		"has-bylaws": true,
		"has-policies": true,
		"has-minutes": true,
		"has-contact-lists": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"certificate"}
}

# Example: No copy of the bylaws
# They have the Certificate of Incorporation, the bylaws are missing,
# they have every policy and rule the Members or the Board adopted,
# they have the minutes of every meeting of the Members,
# the Board and committees, and they have the names
# and contacts of each Director, Gardener, Representative and Alternate.
# The answer should be no, because of (b).

# METADATA
# title: "No copy of the bylaws"
# custom:
#   example:
#     id: "not-bylaws"
#     title: "No copy of the bylaws"
#     facts:
#       "has-certificate": true
#       "has-bylaws": false
#       "has-policies": true
#       "has-minutes": true
#       "has-contact-lists": true
#     expect: {allow: false, because: ["bylaws"]}
test_not_bylaws if {
	answer := policy.decision with input as {"facts": {
		"has-certificate": true,
		"has-bylaws": false,
		"has-policies": true,
		"has-minutes": true,
		"has-contact-lists": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"bylaws"}
}

# Example: A policy adopted last year is missing
# They have the Certificate of Incorporation, they have these bylaws,
# some adopted policies are missing, they have the minutes of every meeting of
# the Members, the Board and committees, and they have the names
# and contacts of each Director, Gardener, Representative and Alternate.
# The answer should be no, because of (c).

# METADATA
# title: "A policy adopted last year is missing"
# custom:
#   example:
#     id: "not-policies"
#     title: "A policy adopted last year is missing"
#     facts:
#       "has-certificate": true
#       "has-bylaws": true
#       "has-policies": false
#       "has-minutes": true
#       "has-contact-lists": true
#     expect: {allow: false, because: ["policies"]}
test_not_policies if {
	answer := policy.decision with input as {"facts": {
		"has-certificate": true,
		"has-bylaws": true,
		"has-policies": false,
		"has-minutes": true,
		"has-contact-lists": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"policies"}
}

# Example: No minutes for March
# They have the Certificate of Incorporation, they have these bylaws,
# they have every policy and rule the Members or the Board adopted,
# some minutes are missing, and they have the names
# and contacts of each Director, Gardener, Representative and Alternate.
# The answer should be no, because of (d).

# METADATA
# title: "No minutes for March"
# custom:
#   example:
#     id: "not-minutes"
#     title: "No minutes for March"
#     facts:
#       "has-certificate": true
#       "has-bylaws": true
#       "has-policies": true
#       "has-minutes": false
#       "has-contact-lists": true
#     expect: {allow: false, because: ["minutes"]}
test_not_minutes if {
	answer := policy.decision with input as {"facts": {
		"has-certificate": true,
		"has-bylaws": true,
		"has-policies": true,
		"has-minutes": false,
		"has-contact-lists": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"minutes"}
}

# Example: No list of Representatives
# They have the Certificate of Incorporation, they have these bylaws,
# they have every policy and rule the Members or the Board adopted,
# they have the minutes of every meeting of the Members,
# the Board and committees, and the contact lists are missing.
# The answer should be no, because of (e).

# METADATA
# title: "No list of Representatives"
# custom:
#   example:
#     id: "not-contacts"
#     title: "No list of Representatives"
#     facts:
#       "has-certificate": true
#       "has-bylaws": true
#       "has-policies": true
#       "has-minutes": true
#       "has-contact-lists": false
#     expect: {allow: false, because: ["contacts"]}
test_not_contacts if {
	answer := policy.decision with input as {"facts": {
		"has-certificate": true,
		"has-bylaws": true,
		"has-policies": true,
		"has-minutes": true,
		"has-contact-lists": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"contacts"}
}

# What it allows in "Everything is in the minute book",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"has-certificate": true,
		"has-bylaws": true,
		"has-policies": true,
		"has-minutes": true,
		"has-contact-lists": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["mlts-books"].decision`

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
