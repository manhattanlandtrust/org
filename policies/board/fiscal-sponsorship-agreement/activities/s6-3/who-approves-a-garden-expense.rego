# METADATA
# title: "Who approves a garden’s expense"
# description: >-
#   MLT answers for every dollar it holds for a garden.
#   Where the garden keeps its own sub-account, it decides its smaller costs
#   itself; anything over what MLT allows, and everything under MLT’s main
#   account, MLT approves first.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-approves-a-gardens-expense"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-approves-a-garden-expense"
#     title: "Who approves a garden’s expense"
#     comments: "file://./comments.md#who-approves-a-gardens-expense"
#     kind: "choice"
#     topic: "money"
#     lead: "A garden’s expense is approved by"
#     facts:
#       - id: "banking"
#         type: "choice"
#         label: "the account the garden’s money is held in"
#         choices:
#           - {id: "sub-account", label: "its own sub-account (Option A)"}
#           - {id: "main-account", label: "MLT’s main account (Option B)"}
#       - id: "approve-everything"
#         type: "yes-no"
#         label: "MLT requires prior approval of all the garden’s expenses"
#         negative: "MLT does not require prior approval of all the
#           garden’s expenses"
#       - id: "has-threshold"
#         type: "yes-no"
#         label: "MLT has set the garden a spending threshold"
#         negative: "MLT has set the garden no spending threshold"
#       - id: "expense-cost"
#         type: "money"
#         label: "the cost of the expense"
#       - id: "threshold"
#         type: "money"
#         label: "the most the garden may spend without asking MLT"
#     outcomes:
#       - {id: "mlt", label: "MLT, in writing, before it is made"}
#       - {id: "garden", label: "the garden, as its own policies say"}
#     cases:
#       - id: "main-account"
#         condition:
#           match: "all"
#           tests: [{fact: "banking", among: ["main-account"]}]
#         outcome: "mlt"
#       - id: "everything"
#         condition:
#           match: "all"
#           tests: [{fact: "approve-everything", is: true}]
#         outcome: "mlt"
#       - id: "over-threshold"
#         condition:
#           match: "all"
#           tests:
#             - fact: "has-threshold"
#               is: true
#             - fact: "expense-cost"
#               compare: "more-than"
#               to: {fact: "threshold"}
#         outcome: "mlt"
#     otherwise: "garden"
#     standard: "finances.fairgarden.org/policies/sponsored-expenses"
#     bindsFollowers: true
package handbook.mlt.policies["who-approves-a-garden-expense"]

import rego.v1

# METADATA
# title: "Who approves a garden’s expense"
# description: "A garden’s expense is approved by the first of these
#   that applies:\n(a) MLT, in writing, before it is made,
#   if the account the garden’s money is held in is MLT’s main account (Option
#   B);\n(b) MLT, in writing, before it is made,
#   if MLT requires prior approval of all the garden’s expenses;\n(c) MLT,
#   in writing, before it is made, if all of these are true:\n      (i) MLT has
#   set the garden a spending threshold;\n      (ii) the cost of the expense is
#   more than the most the garden may spend without asking MLT;\n(d) the garden,
#   as its own policies say, in any other case."
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "banking"
#     - "approve-everything"
#     - "has-threshold"
#     - "expense-cost"
#     - "threshold"
#   standard: "finances.fairgarden.org/policies/sponsored-expenses"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/sponsored-expenses"
#       - "who-approves-a-garden-expense"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# banking: the account the garden’s money is held in;
# one of sub-account, main-account
# approve-everything: whether MLT requires prior approval of all the garden’s
# expenses; true or false
# has-threshold: whether MLT has set the garden a spending threshold;
# true or false
# expense-cost: the cost of the expense; an amount
# threshold: the most the garden may spend without asking MLT; an amount
told_fact("banking") := input.facts.banking if {
	is_string(input.facts.banking)
	input.facts.banking in {"sub-account", "main-account"}
}

told_fact("approve-everything") := input.facts["approve-everything"] if is_boolean(input.facts["approve-everything"])

told_fact("has-threshold") := input.facts["has-threshold"] if is_boolean(input.facts["has-threshold"])

told_fact("expense-cost") := input.facts["expense-cost"] if is_number(input.facts["expense-cost"])

told_fact("threshold") := input.facts.threshold if is_number(input.facts.threshold)

fact_pairs contains [id, value] if {
	some id in ["banking", "approve-everything", "has-threshold", "expense-cost", "threshold"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["banking", "approve-everything", "has-threshold", "expense-cost", "threshold"]
	not id in told
]

# (a) MLT, in writing, before it is made, if the account the garden’s money is
#     held in is MLT’s main account (Option B)
fits contains "main-account" if facts.banking == "main-account"

# (b) MLT, in writing, before it is made, if MLT requires prior approval of all
#     the garden’s expenses
fits contains "everything" if facts["approve-everything"] == true

# (c) MLT, in writing, before it is made, if all of these are true:
#       (i) MLT has set the garden a spending threshold;
#       (ii) the cost of the expense is more than the most the garden may spend
#            without asking MLT
fits contains "over-threshold" if {
	facts["has-threshold"] == true
	facts["expense-cost"] > facts.threshold
}

default first_fit := "garden"

# The first case that fits is the answer, and otherwise the last.
first_fit := "mlt" if {
	"main-account" in fits
} else := "mlt" if {
	"everything" in fits
} else := "mlt" if {
	"over-threshold" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"mlt": "MLT, in writing, before it is made", "garden": "the garden, as its own policies say"}
