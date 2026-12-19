# METADATA
# title: "Which petty cash rule controls"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#which-petty-cash-rule-controls"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-which-petty-cash-rule-controls"
#     title: "Which petty cash rule controls"
#     comments: "file://./comments.md#which-petty-cash-rule-controls"
#     kind: "choice"
#     topic: "money"
#     lead: "Where petty cash rules differ, what controls is"
#     facts:
#       - id: "against-the-fsa"
#         type: "yes-no"
#         label: "these procedures and the FSA differ"
#         negative: "a garden’s own rules and these procedures differ"
#     outcomes:
#       - {id: "fsa", label: "the Fiscal Sponsorship Agreement"}
#       - {id: "procedures", label: "these procedures"}
#     cases:
#       - id: "fsa"
#         condition:
#           match: "all"
#           tests: [{fact: "against-the-fsa", is: true}]
#         outcome: "fsa"
#     otherwise: "procedures"
#     bindsFollowers: true
package handbook.mlt.policies["garden-which-petty-cash-rule-controls"]

import rego.v1

# METADATA
# title: "Which petty cash rule controls"
# description: >-
#   Where petty cash rules differ, what controls is the first of these
#   that applies:
#
#   (a) the Fiscal Sponsorship Agreement, if these procedures
#   and the FSA differ;
#
#   (b) these procedures, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "against-the-fsa"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# against-the-fsa: whether these procedures and the FSA differ; true or false
told_fact("against-the-fsa") := input.facts["against-the-fsa"] if is_boolean(input.facts["against-the-fsa"])

fact_pairs contains ["against-the-fsa", value] if value := told_fact("against-the-fsa")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["against-the-fsa"] if not "against-the-fsa" in told

# (a) the Fiscal Sponsorship Agreement, if these procedures and the FSA differ
fits contains "fsa" if facts["against-the-fsa"] == true

default first_fit := "procedures"

# The first case that fits is the answer, and otherwise the last.
first_fit := "fsa" if {
	"fsa" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"fsa": "the Fiscal Sponsorship Agreement", "procedures": "these procedures"}
