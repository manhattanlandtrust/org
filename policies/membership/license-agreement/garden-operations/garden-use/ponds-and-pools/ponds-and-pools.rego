# METADATA
# title: "Ponds and pools"
# description: "Nobody is hurt in the water, children least of all."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#ponds-and-pools"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "ponds-and-pools"
#     title: "Ponds and pools"
#     comments: "file://./comments.md#ponds-and-pools"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A pond or pool in a garden"
#     action: "stay in use"
#     facts:
#       - id: "kept-up"
#         type: "yes-no"
#         label: "it is properly maintained"
#         negative: "it is not maintained"
#       - id: "supervised"
#         type: "yes-no"
#         label: "its use is supervised"
#         negative: "nobody supervises its use"
#     requirements:
#       - id: "kept-up"
#         condition: {match: "all", tests: [{fact: "kept-up", is: true}]}
#         reason: "Every pond or pool, for children or adults,
#           is properly maintained."
#       - id: "supervised"
#         condition: {match: "all", tests: [{fact: "supervised", is: true}]}
#         reason: "Its use is supervised."
#     bindsFollowers: true
package handbook.mlt.policies["ponds-and-pools"]

import rego.v1

# METADATA
# title: "Ponds and pools"
# description: >-
#   A pond or pool in a garden may stay in use only if all of these are true:
#
#   (a) it is properly maintained;
#
#   (b) its use is supervised.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "kept-up"
#     - "supervised"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement": ["ponds-and-pools"]
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kept-up: whether it is properly maintained; true or false
# supervised: whether its use is supervised; true or false
told_fact("kept-up") := input.facts["kept-up"] if is_boolean(input.facts["kept-up"])

told_fact("supervised") := input.facts.supervised if is_boolean(input.facts.supervised)

fact_pairs contains [id, value] if {
	some id in ["kept-up", "supervised"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["kept-up", "supervised"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is properly maintained
met contains "kept-up" if facts["kept-up"] == true

# (b) its use is supervised
met contains "supervised" if facts.supervised == true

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
#     "kept-up": "Every pond or pool, for children or adults,
#       is properly maintained."
#     supervised: "Its use is supervised."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
