# METADATA
# title: "Suspending a garden’s debit cards"
# description: >-
#   A debit card spends at once, so it is stopped as soon as something
#   looks wrong.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#suspending-a-gardens-debit-cards"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "suspending-a-debit-card"
#     title: "Suspending a garden’s debit cards"
#     comments: "file://./comments.md#suspending-a-gardens-debit-cards"
#     kind: "permission"
#     topic: "money"
#     subject: "MLT"
#     action: "suspend or deactivate a garden’s debit cards"
#     facts:
#       - id: "suspected-misuse"
#         type: "yes-no"
#         label: "MLT suspects misuse"
#         negative: "MLT suspects no misuse"
#       - id: "procedures-broken"
#         type: "yes-no"
#         label: "the debit card procedures were not followed"
#         negative: "the debit card procedures were followed"
#     requirements:
#       - id: "cause"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "suspected-misuse", is: true}
#             - {fact: "procedures-broken", is: true}
#         reason: "MLT suspends a card where it suspects misuse,
#           or its procedures were not followed."
#     bindsFollowers: true
package handbook.mlt.policies["suspending-a-debit-card"]

import rego.v1

# METADATA
# title: "Suspending a garden’s debit cards"
# description: >-
#   MLT may suspend or deactivate a garden’s debit cards only
#   if at least one of these is true:
#     (i) MLT suspects misuse;
#     (ii) the debit card procedures were not followed.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "suspected-misuse"
#     - "procedures-broken"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "suspending-a-debit-card"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# suspected-misuse: whether MLT suspects misuse; true or false
# procedures-broken: whether the debit card procedures were not followed;
# true or false
told_fact("suspected-misuse") := input.facts["suspected-misuse"] if is_boolean(input.facts["suspected-misuse"])

told_fact("procedures-broken") := input.facts["procedures-broken"] if is_boolean(input.facts["procedures-broken"])

fact_pairs contains [id, value] if {
	some id in ["suspected-misuse", "procedures-broken"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["suspected-misuse", "procedures-broken"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) MLT suspects misuse;
#       (ii) the debit card procedures were not followed
met contains "cause" if facts["suspected-misuse"] == true

met contains "cause" if facts["procedures-broken"] == true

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
#     cause: "MLT suspends a card where it suspects misuse,
#       or its procedures were not followed."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
