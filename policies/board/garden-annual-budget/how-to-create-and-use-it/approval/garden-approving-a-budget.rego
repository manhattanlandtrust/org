# METADATA
# title: "Approving a budget"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#approving-a-budget"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-approving-a-budget"
#     title: "Approving a budget"
#     comments: "file://./comments.md#approving-a-budget"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s budget"
#     verb: "is"
#     action: "approved"
#     facts:
#       - id: "voted-on"
#         type: "yes-no"
#         label: "it was presented and voted on at a garden meeting,
#           or as the garden decides things"
#         negative: "nobody voted on it"
#     requirements:
#       - id: "voted-on"
#         condition: {match: "all", tests: [{fact: "voted-on", is: true}]}
#         reason: "It is voted on."
#     bindsFollowers: true
package handbook.mlt.policies["garden-approving-a-budget"]

import rego.v1

# METADATA
# title: "Approving a budget"
# description: >-
#   A garden’s budget is approved only if it was presented
#   and voted on at a garden meeting, or as the garden decides things.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "voted-on"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# voted-on: whether it was presented and voted on at a garden meeting,
# or as the garden decides things; true or false
told_fact("voted-on") := input.facts["voted-on"] if is_boolean(input.facts["voted-on"])

fact_pairs contains ["voted-on", value] if value := told_fact("voted-on")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["voted-on"] if not "voted-on" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it was presented and voted on at a garden meeting,
#     or as the garden decides things
met contains "voted-on" if facts["voted-on"] == true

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
#   reason_words: {"voted-on": "It is voted on."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
