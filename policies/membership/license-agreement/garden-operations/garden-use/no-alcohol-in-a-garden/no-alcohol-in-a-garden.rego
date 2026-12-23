# METADATA
# title: "No alcohol in a garden"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#no-alcohol-in-a-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "no-alcohol-in-a-garden"
#     title: "No alcohol in a garden"
#     comments: "file://./comments.md#no-alcohol-in-a-garden"
#     kind: "permission"
#     topic: "conduct"
#     subject: "An activity"
#     action: "take place in a garden or on its sidewalk"
#     facts:
#       - id: "alcohol"
#         type: "yes-no"
#         label: "alcohol is drunk, made or sold"
#         negative: "no alcohol is drunk, made or sold"
#     requirements:
#       - id: "alcohol"
#         condition: {match: "all", tests: [{fact: "alcohol", is: false}]}
#         reason: "No alcohol is consumed, produced or sold in a garden
#           or on its sidewalk."
#     bindsFollowers: true
package handbook.mlt.policies["no-alcohol-in-a-garden"]

import rego.v1

# METADATA
# title: "No alcohol in a garden"
# description: >-
#   An activity may take place in a garden or on its sidewalk only
#   if no alcohol is drunk, made or sold.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "alcohol"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "no-alcohol-in-a-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# alcohol: whether alcohol is drunk, made or sold; true or false
told_fact("alcohol") := input.facts.alcohol if is_boolean(input.facts.alcohol)

fact_pairs contains ["alcohol", value] if value := told_fact("alcohol")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["alcohol"] if not "alcohol" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) no alcohol is drunk, made or sold
met contains "alcohol" if facts.alcohol == false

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
#     alcohol: "No alcohol is consumed, produced or sold in a garden
#       or on its sidewalk."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
