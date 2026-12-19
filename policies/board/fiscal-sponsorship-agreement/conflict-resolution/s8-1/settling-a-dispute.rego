# METADATA
# title: "Settling a dispute"
# description: >-
#   MLT and a garden settle disagreements by talking, then mediation,
#   before anything else.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#settling-a-dispute"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "settling-a-dispute"
#     title: "Settling a dispute"
#     comments: "file://./comments.md#settling-a-dispute"
#     kind: "choice"
#     topic: "grievances"
#     lead: "In a dispute between MLT and a garden, the next step is"
#     facts:
#       - id: "talked-in-good-faith"
#         type: "yes-no"
#         label: "they have talked it through in good faith"
#         negative: "they have not talked it through yet"
#       - id: "mediated"
#         type: "yes-no"
#         label: "they have tried mediation"
#         negative: "they have not tried mediation"
#     outcomes:
#       - id: "talk"
#         label: "a direct, respectful conversation in good faith"
#       - id: "mediate"
#         label: "mediation"
#       - id: "court"
#         label: "whatever else the law allows: for a claim under the License
#           Agreement, the courts of New York City,
#           or arbitration if both agree"
#     cases:
#       - id: "first-talk"
#         condition:
#           match: "all"
#           tests: [{fact: "talked-in-good-faith", is: false}]
#         outcome: "talk"
#       - id: "then-mediate"
#         condition: {match: "all", tests: [{fact: "mediated", is: false}]}
#         outcome: "mediate"
#     otherwise: "court"
#     standard: "procedure.fairgarden.org/policies/disputes"
#     bindsFollowers: true
package handbook.mlt.policies["settling-a-dispute"]

import rego.v1

# METADATA
# title: "Settling a dispute"
# description: >-
#   In a dispute between MLT and a garden, the next step is the first of these
#   that applies:
#
#   (a) a direct, respectful conversation in good faith,
#   if they have not talked it through yet;
#
#   (b) mediation, if they have not tried mediation;
#
#   (c) whatever else the law allows: for a claim under the License Agreement,
#   the courts of New York City, or arbitration if both agree,
#   in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "grievances"
#   facts:
#     - "talked-in-good-faith"
#     - "mediated"
#   standard: "procedure.fairgarden.org/policies/disputes"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "procedure.fairgarden.org/policies/disputes"
#       - "settling-a-dispute"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# talked-in-good-faith: whether they have talked it through in good faith;
# true or false
# mediated: whether they have tried mediation; true or false
told_fact("talked-in-good-faith") := input.facts["talked-in-good-faith"] if {
	is_boolean(input.facts["talked-in-good-faith"])
}

told_fact("mediated") := input.facts.mediated if is_boolean(input.facts.mediated)

fact_pairs contains [id, value] if {
	some id in ["talked-in-good-faith", "mediated"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["talked-in-good-faith", "mediated"]; not id in told]

# (a) a direct, respectful conversation in good faith,
#     if they have not talked it through yet
fits contains "first-talk" if facts["talked-in-good-faith"] == false

# (b) mediation, if they have not tried mediation
fits contains "then-mediate" if facts.mediated == false

default first_fit := "court"

# The first case that fits is the answer, and otherwise the last.
first_fit := "talk" if {
	"first-talk" in fits
} else := "mediate" if {
	"then-mediate" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
# METADATA
# custom:
#   labels:
#     talk: "a direct, respectful conversation in good faith"
#     mediate: "mediation"
#     court: "whatever else the law allows: for a claim under the License
#       Agreement, the courts of New York City, or arbitration if both agree"
labels := said.custom.labels if said := rego.metadata.rule()
