# The examples of Donation boxes, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["donation-boxes_test"]

import data.handbook.mlt.policies["donation-boxes"] as policy
import data.org.fairgarden.donations.policies["donation-boxes"] as standard
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A labeled, locked box by the gate, checked every week
# It is a fixed box, kept in the garden, it is clearly labeled as given to “The
# Manhattan Land Trust for the benefit of” the garden, it locks,
# and only authorized people, such as the President,
# the Treasurer and the account signers, hold its keys, it is checked regularly,
# nobody approved it first, and nobody watches it the whole event.
# The answer should be yes.

# METADATA
# title: "A labeled, locked box by the gate, checked every week"
# custom:
#   example:
#     id: "by-the-gate"
#     title: "A labeled, locked box by the gate, checked every week"
#     facts:
#       portable: false
#       labeled: true
#       lockable: true
#       monitored: true
#       "approved-first": false
#       supervised: false
#     expect: {allow: true}
test_by_the_gate if {
	answer := policy.decision with input as {"facts": {
		"portable": false,
		"labeled": true,
		"lockable": true,
		"monitored": true,
		"approved-first": false,
		"supervised": false,
	}}
	answer.allow == true
}

# Example: A labeled, locked box at the harvest fair, approved and watched
# It is a portable box, for an event, it is clearly labeled as given to “The
# Manhattan Land Trust for the benefit of” the garden, it locks,
# and only authorized people, such as the President,
# the Treasurer and the account signers, hold its keys,
# it is not checked regularly, the Garden Treasurer,
# or another designated officer, approved it first,
# and a garden member watches it the whole event.
# The answer should be yes.

# METADATA
# title: "A labeled, locked box at the harvest fair, approved and watched"
# custom:
#   example:
#     id: "at-the-fair"
#     title: "A labeled, locked box at the harvest fair, approved and watched"
#     facts:
#       portable: true
#       labeled: true
#       lockable: true
#       monitored: false
#       "approved-first": true
#       supervised: true
#     expect: {allow: true}
test_at_the_fair if {
	answer := policy.decision with input as {"facts": {
		"portable": true,
		"labeled": true,
		"lockable": true,
		"monitored": false,
		"approved-first": true,
		"supervised": true,
	}}
	answer.allow == true
}

# Example: A coffee can by the gate
# It is a fixed box, kept in the garden, it is not labeled that way, it locks,
# and only authorized people, such as the President,
# the Treasurer and the account signers, hold its keys, it is checked regularly,
# nobody approved it first, and nobody watches it the whole event.
# The answer should be no, because of (a).

# METADATA
# title: "A coffee can by the gate"
# custom:
#   example:
#     id: "unlabeled"
#     title: "A coffee can by the gate"
#     facts:
#       portable: false
#       labeled: false
#       lockable: true
#       monitored: true
#       "approved-first": false
#       supervised: false
#     expect: {allow: false, because: ["label"]}
test_unlabeled if {
	answer := policy.decision with input as {"facts": {
		"portable": false,
		"labeled": false,
		"lockable": true,
		"monitored": true,
		"approved-first": false,
		"supervised": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"label"}
}

# Example: A box at the fair left on a table
# It is a portable box, for an event, it is clearly labeled as given to “The
# Manhattan Land Trust for the benefit of” the garden, it locks,
# and only authorized people, such as the President,
# the Treasurer and the account signers, hold its keys,
# it is not checked regularly, the Garden Treasurer,
# or another designated officer, approved it first,
# and nobody watches it the whole event.
# The answer should be no, because of (e).

# METADATA
# title: "A box at the fair left on a table"
# custom:
#   example:
#     id: "left-alone"
#     title: "A box at the fair left on a table"
#     facts:
#       portable: true
#       labeled: true
#       lockable: true
#       monitored: false
#       "approved-first": true
#       supervised: false
#     expect: {allow: false, because: ["supervised"]}
test_left_alone if {
	answer := policy.decision with input as {"facts": {
		"portable": true,
		"labeled": true,
		"lockable": true,
		"monitored": false,
		"approved-first": true,
		"supervised": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"supervised"}
}

# What it allows in "A labeled, locked box by the gate, checked every week",
# nothing these documents follow refuses outright in the standard it answers.
test_by_the_gate_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"portable": false,
		"labeled": true,
		"lockable": true,
		"monitored": true,
		"approved-first": false,
		"supervised": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A labeled, locked box at the harvest fair,
# approved and watched", nothing these documents follow refuses outright in the
# standard it answers.
test_at_the_fair_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"portable": true,
		"labeled": true,
		"lockable": true,
		"monitored": false,
		"approved-first": true,
		"supervised": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A coffee can by the gate", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_unlabeled_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"portable": false,
		"labeled": false,
		"lockable": true,
		"monitored": true,
		"approved-first": false,
		"supervised": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A box at the fair left on a table",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_left_alone_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"portable": true,
		"labeled": true,
		"lockable": true,
		"monitored": false,
		"approved-first": true,
		"supervised": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A coffee can by the gate", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_unlabeled_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"portable": false,
		"labeled": false,
		"lockable": true,
		"monitored": true,
		"approved-first": false,
		"supervised": false,
		"clause": "donations.fairgarden.org/policies/donation-boxes",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A box at the fair left on a table",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_left_alone_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"portable": true,
		"labeled": true,
		"lockable": true,
		"monitored": false,
		"approved-first": true,
		"supervised": false,
		"clause": "donations.fairgarden.org/policies/donation-boxes",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["donation-boxes"].decision`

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
