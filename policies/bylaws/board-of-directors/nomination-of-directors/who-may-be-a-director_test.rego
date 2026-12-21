# The examples of Who may be a Director, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["who-may-be-a-director_test"]

import data.handbook.mlt.policies["who-may-be-a-director"] as policy
import data.org.fairgarden.membership.policies.directorship as standard
import rego.v1

# Example: A gardener of 40 standing for the first time
# The candidate’s age is 40 years, the candidate is not a Representative
# or Alternate of a Member Garden, the candidate has not just served two terms
# in a row as a Director, the number of Member Gardens voting to set aside the
# two-term limit is 0 (0%), the number of Member Gardens is 12,
# and the candidate meets the Board’s additional qualifications.
# The answer should be yes.

# METADATA
# title: "A gardener of 40 standing for the first time"
# custom:
#   example:
#     id: "new-candidate"
#     title: "A gardener of 40 standing for the first time"
#     facts:
#       "candidate-age": 40
#       "is-representative": false
#       "served-two-terms": false
#       "set-aside-votes": 0
#       "all-members": 12
#       "meets-additional-qualifications": true
#     expect: {allow: true}
test_new_candidate if {
	answer := policy.decision with input as {"facts": {
		"candidate-age": 40,
		"is-representative": false,
		"served-two-terms": false,
		"set-aside-votes": 0,
		"all-members": 12,
		"meets-additional-qualifications": true,
	}}
	answer.allow == true
}

# Example: A Director after two terms, whom eight of twelve gardens vote to keep
# The candidate’s age is 60 years, the candidate is not a Representative
# or Alternate of a Member Garden, the candidate has just served two terms in a
# row as a Director, the number of Member Gardens voting to set aside the
# two-term limit is 8 (66.7%), the number of Member Gardens is 12,
# and the candidate meets the Board’s additional qualifications.
# The answer should be yes.

# METADATA
# title: "A Director after two terms, whom eight of twelve gardens vote to keep"
# custom:
#   example:
#     id: "kept-on"
#     title: "A Director after two terms, whom eight of twelve gardens vote
#       to keep"
#     facts:
#       "candidate-age": 60
#       "is-representative": false
#       "served-two-terms": true
#       "set-aside-votes": 8
#       "all-members": 12
#       "meets-additional-qualifications": true
#     expect: {allow: true}
test_kept_on if {
	answer := policy.decision with input as {"facts": {
		"candidate-age": 60,
		"is-representative": false,
		"served-two-terms": true,
		"set-aside-votes": 8,
		"all-members": 12,
		"meets-additional-qualifications": true,
	}}
	answer.allow == true
}

# Example: A Director after two terms, whom seven of twelve gardens vote to keep
# The candidate’s age is 60 years, the candidate is not a Representative
# or Alternate of a Member Garden, the candidate has just served two terms in a
# row as a Director, the number of Member Gardens voting to set aside the
# two-term limit is 7 (58.3%), the number of Member Gardens is 12,
# and the candidate meets the Board’s additional qualifications.
# The answer should be no, because of (c).

# METADATA
# title: "A Director after two terms, whom seven of twelve gardens vote to keep"
# custom:
#   example:
#     id: "third-term"
#     title: "A Director after two terms, whom seven of twelve gardens vote
#       to keep"
#     facts:
#       "candidate-age": 60
#       "is-representative": false
#       "served-two-terms": true
#       "set-aside-votes": 7
#       "all-members": 12
#       "meets-additional-qualifications": true
#     expect: {allow: false, because: ["two-terms"]}
test_third_term if {
	answer := policy.decision with input as {"facts": {
		"candidate-age": 60,
		"is-representative": false,
		"served-two-terms": true,
		"set-aside-votes": 7,
		"all-members": 12,
		"meets-additional-qualifications": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-terms"}
}

# Example: A garden’s Representative standing for the Board
# The candidate’s age is 35 years, the candidate is a Representative
# or Alternate of a Member Garden, the candidate has not just served two terms
# in a row as a Director, the number of Member Gardens voting to set aside the
# two-term limit is 0 (0%), the number of Member Gardens is 12,
# and the candidate meets the Board’s additional qualifications.
# The answer should be no, because of (b).

# METADATA
# title: "A garden’s Representative standing for the Board"
# custom:
#   example:
#     id: "representative"
#     title: "A garden’s Representative standing for the Board"
#     facts:
#       "candidate-age": 35
#       "is-representative": true
#       "served-two-terms": false
#       "set-aside-votes": 0
#       "all-members": 12
#       "meets-additional-qualifications": true
#     expect: {allow: false, because: ["not-a-representative"]}
test_representative if {
	answer := policy.decision with input as {"facts": {
		"candidate-age": 35,
		"is-representative": true,
		"served-two-terms": false,
		"set-aside-votes": 0,
		"all-members": 12,
		"meets-additional-qualifications": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-a-representative"}
}

# Example: A gardener of 17
# The candidate’s age is 17 years, the candidate is not a Representative
# or Alternate of a Member Garden, the candidate has not just served two terms
# in a row as a Director, the number of Member Gardens voting to set aside the
# two-term limit is 0 (0%), the number of Member Gardens is 12,
# and the candidate meets the Board’s additional qualifications.
# The answer should be no, because of (a).

# METADATA
# title: "A gardener of 17"
# custom:
#   example:
#     id: "seventeen"
#     title: "A gardener of 17"
#     facts:
#       "candidate-age": 17
#       "is-representative": false
#       "served-two-terms": false
#       "set-aside-votes": 0
#       "all-members": 12
#       "meets-additional-qualifications": true
#     expect: {allow: false, because: ["adult"]}
test_seventeen if {
	answer := policy.decision with input as {"facts": {
		"candidate-age": 17,
		"is-representative": false,
		"served-two-terms": false,
		"set-aside-votes": 0,
		"all-members": 12,
		"meets-additional-qualifications": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"adult"}
}

# Example: A gardener of 40 standing for the first time,
# but not what the Board added
# The candidate’s age is 40 years, the candidate is not a Representative
# or Alternate of a Member Garden, the candidate has not just served two terms
# in a row as a Director, the number of Member Gardens voting to set aside the
# two-term limit is 0 (0%), the number of Member Gardens is 12,
# and the candidate does not meet the Board’s additional qualifications.
# The answer should be no, because of (d).

# METADATA
# title: "A gardener of 40 standing for the first time, but not what the Board added"
# custom:
#   example:
#     id: "not-meets-additional-qualifications"
#     title: "A gardener of 40 standing for the first time,
#       but not what the Board added"
#     facts:
#       "candidate-age": 40
#       "is-representative": false
#       "served-two-terms": false
#       "set-aside-votes": 0
#       "all-members": 12
#       "meets-additional-qualifications": false
#     expect: {allow: false, because: ["meets-additional-qualifications"]}
test_not_meets_additional_qualifications if {
	answer := policy.decision with input as {"facts": {
		"candidate-age": 40,
		"is-representative": false,
		"served-two-terms": false,
		"set-aside-votes": 0,
		"all-members": 12,
		"meets-additional-qualifications": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"meets-additional-qualifications"}
}

# What it allows in "A gardener of 40 standing for the first time",
# nothing these documents follow refuses outright in the standard it answers.
test_new_candidate_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"candidate-age": 40,
		"is-representative": false,
		"served-two-terms": false,
		"set-aside-votes": 0,
		"all-members": 12,
		"meets-additional-qualifications": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A Director after two terms, whom eight of twelve gardens
# vote to keep", nothing these documents follow refuses outright in the standard
# it answers.
test_kept_on_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"candidate-age": 60,
		"is-representative": false,
		"served-two-terms": true,
		"set-aside-votes": 8,
		"all-members": 12,
		"meets-additional-qualifications": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["who-may-be-a-director"].decision`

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
