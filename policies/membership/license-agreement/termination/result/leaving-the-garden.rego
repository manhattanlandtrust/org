# METADATA
# title: "Leaving the garden"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#leaving-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "leaving-the-garden"
#     title: "Leaving the garden"
#     comments: "file://./comments.md#leaving-the-garden"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A garden group whose license has ended or is suspended"
#     verb: "is"
#     action: "gone as it should be"
#     facts:
#       - id: "left"
#         type: "yes-no"
#         label: "it has left the Garden"
#         negative: "it is still in the Garden"
#       - id: "keys-returned"
#         type: "yes-no"
#         label: "it gave the Executive Director, or an officer,
#           the keys to every gate, shed and structure"
#         negative: "it kept some keys"
#     requirements:
#       - id: "left"
#         condition: {match: "all", tests: [{fact: "left", is: true}]}
#         reason: "It leaves the Garden."
#       - id: "keys"
#         condition: {match: "all", tests: [{fact: "keys-returned", is: true}]}
#         reason: "It gives back every key."
#     bindsFollowers: true
package handbook.mlt.policies["leaving-the-garden"]

import rego.v1

# METADATA
# title: "Leaving the garden"
# description: >-
#   A garden group whose license has ended or is suspended is gone as it should
#   be only if all of these are true:
#
#   (a) it has left the Garden;
#
#   (b) it gave the Executive Director, or an officer, the keys to every gate,
#   shed and structure.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "left"
#     - "keys-returned"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "leaving-the-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# left: whether it has left the Garden; true or false
# keys-returned: whether it gave the Executive Director, or an officer,
# the keys to every gate, shed and structure; true or false
told_fact("left") := input.facts.left if is_boolean(input.facts.left)

told_fact("keys-returned") := input.facts["keys-returned"] if is_boolean(input.facts["keys-returned"])

fact_pairs contains [id, value] if {
	some id in ["left", "keys-returned"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["left", "keys-returned"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it has left the Garden
met contains "left" if facts.left == true

# (b) it gave the Executive Director, or an officer, the keys to every gate,
#     shed and structure
met contains "keys" if facts["keys-returned"] == true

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
#     left: "It leaves the Garden."
#     keys: "It gives back every key."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
