# METADATA
# title: "A garden’s petty cash rules, or MLT’s"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-gardens-petty-cash-rules-or-mlts"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-or-mlt-petty-cash-rules"
#     title: "A garden’s petty cash rules, or MLT’s"
#     comments: "file://./comments.md#a-gardens-petty-cash-rules-or-mlts"
#     kind: "choice"
#     topic: "money"
#     lead: "Where a garden’s own petty cash rules and MLT’s differ,
#       what prevails is"
#     facts:
#       - id: "they-differ"
#         type: "yes-no"
#         label: "they differ"
#         negative: "they do not differ"
#     outcomes:
#       - {id: "mlt", label: "MLT’s procedures"}
#       - {id: "garden", label: "the garden’s own rules"}
#     cases:
#       - id: "mlt"
#         condition: {match: "all", tests: [{fact: "they-differ", is: true}]}
#         outcome: "mlt"
#     otherwise: "garden"
#     bindsFollowers: true
package handbook.mlt.policies["garden-or-mlt-petty-cash-rules"]

import rego.v1

# METADATA
# title: "A garden’s petty cash rules, or MLT’s"
# description: >-
#   Where a garden’s own petty cash rules and MLT’s differ,
#   what prevails is the first of these that applies:
#
#   (a) MLT’s procedures, if they differ;
#
#   (b) the garden’s own rules, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "they-differ"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# they-differ: whether they differ; true or false
told_fact("they-differ") := input.facts["they-differ"] if is_boolean(input.facts["they-differ"])

fact_pairs contains ["they-differ", value] if value := told_fact("they-differ")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["they-differ"] if not "they-differ" in told

# (a) MLT’s procedures, if they differ
fits contains "mlt" if facts["they-differ"] == true

default first_fit := "garden"

# The first case that fits is the answer, and otherwise the last.
first_fit := "mlt" if {
	"mlt" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"mlt": "MLT’s procedures", "garden": "the garden’s own rules"}
