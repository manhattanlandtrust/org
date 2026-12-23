# METADATA
# title: "Keys to a garden"
# description: >-
#   Members can only care for their beds, and the garden, if they can get in;
#   and MLT has to be able to get in to the land it owns.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keys-to-a-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keys-to-a-garden"
#     title: "Keys to a garden"
#     comments: "file://./comments.md#keys-to-a-garden"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A garden’s keys"
#     verb: "are"
#     action: "in order"
#     facts:
#       - id: "key-procedures-adopted"
#         type: "yes-no"
#         label: "the group has adopted procedures for giving out keys
#           and a policy on their misuse"
#         negative: "the group has no procedures for keys"
#       - id: "sponsor-has-current-key"
#         type: "yes-no"
#         label: "MLT has a copy of the key, or the combination,
#           to the gates as they are locked now"
#         negative: "MLT has no copy of the current key or combination"
#       - id: "members-have-access"
#         type: "yes-no"
#         label: "every member can get in at reasonable times"
#         negative: "some members cannot get in at reasonable times"
#     requirements:
#       - id: "procedures"
#         condition:
#           match: "all"
#           tests: [{fact: "key-procedures-adopted", is: true}]
#         reason: "Adopt procedures for giving out keys,
#           and a policy on their misuse."
#       - id: "mlt-copy"
#         condition:
#           match: "all"
#           tests: [{fact: "sponsor-has-current-key", is: true}]
#         reason: "Give MLT a copy of the key or combination, promptly,
#           whenever a lock changes."
#       - id: "access"
#         condition:
#           match: "all"
#           tests: [{fact: "members-have-access", is: true}]
#         reason: "Every member has to be able to get into the garden,
#           and to its tools, at reasonable times."
#     standard: "operations.fairgarden.org/policies/keys"
#     bindsFollowers: true
package handbook.mlt.policies["keys-to-a-garden"]

import rego.v1

# METADATA
# title: "Keys to a garden"
# description: >-
#   A garden’s keys are in order only if all of these are true:
#
#   (a) the group has adopted procedures for giving out keys
#   and a policy on their misuse;
#
#   (b) MLT has a copy of the key, or the combination,
#   to the gates as they are locked now;
#
#   (c) every member can get in at reasonable times.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "key-procedures-adopted"
#     - "sponsor-has-current-key"
#     - "members-have-access"
#   standard: "operations.fairgarden.org/policies/keys"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "operations.fairgarden.org/policies/keys"
#       - "keys-to-a-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# key-procedures-adopted: whether the group has adopted procedures for giving
# out keys and a policy on their misuse; true or false
# sponsor-has-current-key: whether MLT has a copy of the key,
# or the combination, to the gates as they are locked now; true or false
# members-have-access: whether every member can get in at reasonable times;
# true or false
told_fact("key-procedures-adopted") := input.facts["key-procedures-adopted"] if {
	is_boolean(input.facts["key-procedures-adopted"])
}

told_fact("sponsor-has-current-key") := input.facts["sponsor-has-current-key"] if {
	is_boolean(input.facts["sponsor-has-current-key"])
}

told_fact("members-have-access") := input.facts["members-have-access"] if is_boolean(input.facts["members-have-access"])

fact_pairs contains [id, value] if {
	some id in ["key-procedures-adopted", "sponsor-has-current-key", "members-have-access"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["key-procedures-adopted", "sponsor-has-current-key", "members-have-access"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the group has adopted procedures for giving out keys
#     and a policy on their misuse
met contains "procedures" if facts["key-procedures-adopted"] == true

# (b) MLT has a copy of the key, or the combination,
#     to the gates as they are locked now
met contains "mlt-copy" if facts["sponsor-has-current-key"] == true

# (c) every member can get in at reasonable times
met contains "access" if facts["members-have-access"] == true

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     procedures: "Adopt procedures for giving out keys,
#       and a policy on their misuse."
#     "mlt-copy": "Give MLT a copy of the key or combination, promptly,
#       whenever a lock changes."
#     access: "Every member has to be able to get into the garden,
#       and to its tools, at reasonable times."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
