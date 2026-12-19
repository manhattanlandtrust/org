# METADATA
# title: "Which rule controls reporting"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#which-rule-controls-reporting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-which-rule-controls-reporting"
#     title: "Which rule controls reporting"
#     comments: "file://./comments.md#which-rule-controls-reporting"
#     kind: "choice"
#     topic: "money"
#     lead: "Where this policy and the FSA differ, what controls is"
#     facts:
#       - id: "they-differ"
#         type: "yes-no"
#         label: "this policy and the FSA say different things"
#         negative: "they say the same"
#     outcomes:
#       - {id: "fsa", label: "the Fiscal Sponsorship Agreement"}
#       - {id: "policy", label: "this policy"}
#     cases:
#       - id: "differ"
#         condition: {match: "all", tests: [{fact: "they-differ", is: true}]}
#         outcome: "fsa"
#     otherwise: "policy"
#     bindsFollowers: true
package handbook.mlt.policies["garden-which-rule-controls-reporting"]

import rego.v1

# METADATA
# title: "Which rule controls reporting"
# description: >-
#   Where this policy and the FSA differ, what controls is the first of these
#   that applies:
#
#   (a) the Fiscal Sponsorship Agreement, if this policy
#   and the FSA say different things;
#
#   (b) this policy, in any other case.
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
# they-differ: whether this policy and the FSA say different things;
# true or false
told_fact("they-differ") := input.facts["they-differ"] if is_boolean(input.facts["they-differ"])

fact_pairs contains ["they-differ", value] if value := told_fact("they-differ")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["they-differ"] if not "they-differ" in told

# (a) the Fiscal Sponsorship Agreement, if this policy
#     and the FSA say different things
fits contains "differ" if facts["they-differ"] == true

default first_fit := "policy"

# The first case that fits is the answer, and otherwise the last.
first_fit := "fsa" if {
	"differ" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"fsa": "the Fiscal Sponsorship Agreement", "policy": "this policy"}
