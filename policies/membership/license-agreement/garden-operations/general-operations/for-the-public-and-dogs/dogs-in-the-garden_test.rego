# The examples of Dogs in the garden, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["dogs-in-the-garden_test"]

import data.handbook.mlt.policies["dogs-in-the-garden"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.operations.policies.animals as standard
import rego.v1

# Example: A neighbor’s dog on a leash, in a garden that allows dogs
# The garden group allows dogs to visit, the dog’s guardian keeps it on a leash
# and watches it all the time, the guardian accepts responsibility for any harm
# or damage the dog does, and the guardian cleans up after the dog.
# The answer should be yes.

# METADATA
# title: "A neighbor’s dog on a leash, in a garden that allows dogs"
# custom:
#   example:
#     id: "on-a-walk"
#     title: "A neighbor’s dog on a leash, in a garden that allows dogs"
#     facts:
#       "group-allows-dogs": true
#       "on-a-leash": true
#       "guardian-responsible": true
#       "cleans-up": true
#     expect: {allow: true}
test_on_a_walk if {
	answer := policy.decision with input as {"facts": {
		"group-allows-dogs": true,
		"on-a-leash": true,
		"guardian-responsible": true,
		"cleans-up": true,
	}}
	answer.allow == true
}

# Example: A dog running loose
# The garden group allows dogs to visit, the dog is not on a leash,
# or not watched, the guardian accepts responsibility for any harm
# or damage the dog does, and the guardian cleans up after the dog.
# The answer should be no, because of (b).

# METADATA
# title: "A dog running loose"
# custom:
#   example:
#     id: "off-leash"
#     title: "A dog running loose"
#     facts:
#       "group-allows-dogs": true
#       "on-a-leash": false
#       "guardian-responsible": true
#       "cleans-up": true
#     expect: {allow: false, because: ["leash"]}
test_off_leash if {
	answer := policy.decision with input as {"facts": {
		"group-allows-dogs": true,
		"on-a-leash": false,
		"guardian-responsible": true,
		"cleans-up": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"leash"}
}

# Example: A dog in a garden that does not allow them
# The garden group does not allow dogs to visit, the dog’s guardian keeps it on
# a leash and watches it all the time, the guardian accepts responsibility for
# any harm or damage the dog does, and the guardian cleans up after the dog.
# The answer should be no, because of (a).

# METADATA
# title: "A dog in a garden that does not allow them"
# custom:
#   example:
#     id: "no-dogs-here"
#     title: "A dog in a garden that does not allow them"
#     facts:
#       "group-allows-dogs": false
#       "on-a-leash": true
#       "guardian-responsible": true
#       "cleans-up": true
#     expect: {allow: false, because: ["allowed"]}
test_no_dogs_here if {
	answer := policy.decision with input as {"facts": {
		"group-allows-dogs": false,
		"on-a-leash": true,
		"guardian-responsible": true,
		"cleans-up": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"allowed"}
}

# What it allows in "A neighbor’s dog on a leash, in a garden that allows dogs",
# nothing these documents follow refuses outright in the standard it answers.
test_on_a_walk_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"group-allows-dogs": true,
		"on-a-leash": true,
		"guardian-responsible": true,
		"cleans-up": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A dog running loose", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_off_leash_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"group-allows-dogs": true,
		"on-a-leash": false,
		"guardian-responsible": true,
		"cleans-up": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A dog in a garden that does not allow them",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_no_dogs_here_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"group-allows-dogs": false,
		"on-a-leash": true,
		"guardian-responsible": true,
		"cleans-up": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A dog running loose", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_off_leash_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"group-allows-dogs": true,
		"on-a-leash": false,
		"guardian-responsible": true,
		"cleans-up": true,
		"clause": "operations.fairgarden.org/policies/animals",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A dog in a garden that does not allow them",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_no_dogs_here_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"group-allows-dogs": false,
		"on-a-leash": true,
		"guardian-responsible": true,
		"cleans-up": true,
		"clause": "operations.fairgarden.org/policies/animals",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["dogs-in-the-garden"].decision`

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
