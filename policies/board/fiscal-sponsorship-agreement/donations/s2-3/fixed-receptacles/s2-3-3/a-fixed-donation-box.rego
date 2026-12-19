# METADATA
# title: "A fixed donation box"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-fixed-donation-box"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-fixed-donation-box"
#     title: "A fixed donation box"
#     comments: "file://./comments.md#a-fixed-donation-box"
#     kind: "permission"
#     topic: "money"
#     subject: "A fixed donation box in the garden"
#     verb: "is"
#     action: "looked after"
#     facts:
#       - id: "monitored"
#         type: "yes-no"
#         label: "it is monitored regularly"
#         negative: "nobody checks on it"
#     requirements:
#       - id: "monitored"
#         condition: {match: "all", tests: [{fact: "monitored", is: true}]}
#         reason: "It is monitored regularly."
#     bindsFollowers: true
package handbook.mlt.policies["a-fixed-donation-box"]

import rego.v1

# METADATA
# title: "A fixed donation box"
# description: >-
#   A fixed donation box in the garden is looked after only
#   if it is monitored regularly.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "monitored"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "a-fixed-donation-box"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# monitored: whether it is monitored regularly; true or false
told_fact("monitored") := input.facts.monitored if is_boolean(input.facts.monitored)

fact_pairs contains ["monitored", value] if value := told_fact("monitored")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["monitored"] if not "monitored" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is monitored regularly
met contains "monitored" if facts.monitored == true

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
#   reason_words: {monitored: "It is monitored regularly."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
