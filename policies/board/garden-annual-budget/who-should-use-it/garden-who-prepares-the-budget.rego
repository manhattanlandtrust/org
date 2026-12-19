# METADATA
# title: "Who prepares the budget"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-prepares-the-budget"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-who-prepares-the-budget"
#     title: "Who prepares the budget"
#     comments: "file://./comments.md#who-prepares-the-budget"
#     kind: "permission"
#     topic: "money"
#     subject: "Someone"
#     action: "prepare and oversee the garden’s annual budget"
#     facts:
#       - id: "responsible-for-it"
#         type: "yes-no"
#         label: "they are the Treasurer, the Finance Committee,
#           or someone designated"
#         negative: "they are not the Treasurer, the Finance Committee,
#           or someone designated"
#     requirements:
#       - id: "responsible-for-it"
#         condition:
#           match: "all"
#           tests: [{fact: "responsible-for-it", is: true}]
#         reason: "The Treasurer, Finance Committee,
#           or someone designated prepares it."
#     bindsFollowers: true
package handbook.mlt.policies["garden-who-prepares-the-budget"]

import rego.v1

# METADATA
# title: "Who prepares the budget"
# description: >-
#   Someone may prepare and oversee the garden’s annual budget only
#   if they are the Treasurer, the Finance Committee, or someone designated.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "responsible-for-it"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# responsible-for-it: whether they are the Treasurer, the Finance Committee,
# or someone designated; true or false
told_fact("responsible-for-it") := input.facts["responsible-for-it"] if is_boolean(input.facts["responsible-for-it"])

fact_pairs contains ["responsible-for-it", value] if value := told_fact("responsible-for-it")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["responsible-for-it"] if not "responsible-for-it" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they are the Treasurer, the Finance Committee, or someone designated
met contains "responsible-for-it" if facts["responsible-for-it"] == true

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
#     "responsible-for-it": "The Treasurer, Finance Committee,
#       or someone designated prepares it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
