# The examples of Keys to a garden, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["keys-to-a-garden_test"]

import data.handbook.mlt.policies["keys-to-a-garden"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.operations.policies.keys as standard
import rego.v1

# Example: Keys handed out by the key keeper, with MLT holding a copy
# The group has adopted procedures for giving out keys
# and a policy on their misuse, MLT has a copy of the key, or the combination,
# to the gates as they are locked now, and every member can get in at
# reasonable times.
# The answer should be yes.

# METADATA
# title: "Keys handed out by the key keeper, with MLT holding a copy"
# custom:
#   example:
#     id: "in-order"
#     title: "Keys handed out by the key keeper, with MLT holding a copy"
#     facts:
#       "key-procedures-adopted": true
#       "sponsor-has-current-key": true
#       "members-have-access": true
#     expect: {allow: true}
test_in_order if {
	answer := policy.decision with input as {"facts": {
		"key-procedures-adopted": true,
		"sponsor-has-current-key": true,
		"members-have-access": true,
	}}
	answer.allow == true
}

# Example: The lock was changed, and MLT was never sent the new combination
# The group has adopted procedures for giving out keys
# and a policy on their misuse, MLT has no copy of the current key
# or combination, and every member can get in at reasonable times.
# The answer should be no, because of (b).

# METADATA
# title: "The lock was changed, and MLT was never sent the new combination"
# custom:
#   example:
#     id: "new-lock"
#     title: "The lock was changed, and MLT was never sent the new combination"
#     facts:
#       "key-procedures-adopted": true
#       "sponsor-has-current-key": false
#       "members-have-access": true
#     expect: {allow: false, because: ["mlt-copy"]}
test_new_lock if {
	answer := policy.decision with input as {"facts": {
		"key-procedures-adopted": true,
		"sponsor-has-current-key": false,
		"members-have-access": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"mlt-copy"}
}

# Example: Some members have no way in
# The group has adopted procedures for giving out keys
# and a policy on their misuse, MLT has a copy of the key, or the combination,
# to the gates as they are locked now, and some members cannot get in at
# reasonable times.
# The answer should be no, because of (c).

# METADATA
# title: "Some members have no way in"
# custom:
#   example:
#     id: "locked-out"
#     title: "Some members have no way in"
#     facts:
#       "key-procedures-adopted": true
#       "sponsor-has-current-key": true
#       "members-have-access": false
#     expect: {allow: false, because: ["access"]}
test_locked_out if {
	answer := policy.decision with input as {"facts": {
		"key-procedures-adopted": true,
		"sponsor-has-current-key": true,
		"members-have-access": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"access"}
}

# What it allows in "Keys handed out by the key keeper,
# with MLT holding a copy", nothing these documents follow refuses outright in
# the standard it answers.
test_in_order_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"key-procedures-adopted": true,
		"sponsor-has-current-key": true,
		"members-have-access": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "The lock was changed, and MLT was never sent the new
# combination", the standard it answers still refuses,
# whatever an organization that follows these documents adds.
test_new_lock_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"key-procedures-adopted": true,
		"sponsor-has-current-key": false,
		"members-have-access": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Some members have no way in",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_locked_out_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"key-procedures-adopted": true,
		"sponsor-has-current-key": true,
		"members-have-access": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The lock was changed, and MLT was never sent the new
# combination", the agreement it is a clause of still refuses,
# whatever an organization that follows these documents adds.
test_new_lock_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"key-procedures-adopted": true,
		"sponsor-has-current-key": false,
		"members-have-access": true,
		"clause": "operations.fairgarden.org/policies/keys",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Some members have no way in",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_locked_out_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"key-procedures-adopted": true,
		"sponsor-has-current-key": true,
		"members-have-access": false,
		"clause": "operations.fairgarden.org/policies/keys",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["keys-to-a-garden"].decision`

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
