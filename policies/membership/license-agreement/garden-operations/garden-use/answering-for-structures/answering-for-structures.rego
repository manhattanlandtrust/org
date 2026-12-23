# METADATA
# title: "Answering for structures"
# description: "What stands in a garden is safe for anyone who comes in."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#answering-for-structures"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "answering-for-structures"
#     title: "Answering for structures"
#     comments: "file://./comments.md#answering-for-structures"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A structure in a garden"
#     action: "stay as it is"
#     facts:
#       - id: "safe"
#         type: "yes-no"
#         label: "it is safe, and a danger to nobody in the garden"
#         negative: "it is unsafe in any way"
#     requirements:
#       - id: "safe"
#         condition: {match: "all", tests: [{fact: "safe", is: true}]}
#         reason: "Existing structures are the garden group’s responsibility,
#           and by signing it states they are safe;
#           MLT may have an unsafe one repaired or removed."
#     bindsFollowers: true
package handbook.mlt.policies["answering-for-structures"]

import rego.v1

# METADATA
# title: "Answering for structures"
# description: >-
#   A structure in a garden may stay as it is only if it is safe,
#   and a danger to nobody in the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "safe"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "answering-for-structures"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# safe: whether it is safe, and a danger to nobody in the garden; true or false
told_fact("safe") := input.facts.safe if is_boolean(input.facts.safe)

fact_pairs contains ["safe", value] if value := told_fact("safe")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["safe"] if not "safe" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is safe, and a danger to nobody in the garden
met contains "safe" if facts.safe == true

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
#     safe: "Existing structures are the garden group’s responsibility,
#       and by signing it states they are safe; MLT may have an unsafe one
#       repaired or removed."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
