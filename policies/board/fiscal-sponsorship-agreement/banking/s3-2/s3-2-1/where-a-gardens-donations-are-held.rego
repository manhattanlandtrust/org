# METADATA
# title: "Where a garden’s donations are held"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#where-a-gardens-donations-are-held"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "where-a-gardens-donations-are-held"
#     title: "Where a garden’s donations are held"
#     comments: "file://./comments.md#where-a-gardens-donations-are-held"
#     kind: "choice"
#     topic: "money"
#     lead: "A garden’s donations are held"
#     facts:
#       - id: "sub-account-suitable"
#         type: "yes-no"
#         label: "the garden and MLT find a sub-account suitable"
#         negative: "the garden or MLT finds a sub-account not suitable"
#     outcomes:
#       - {id: "sub-account", label: "in its sub-account (Option A)"}
#       - {id: "main-account", label: "in MLT’s main account (Option B)"}
#     cases:
#       - id: "sub"
#         condition:
#           match: "all"
#           tests: [{fact: "sub-account-suitable", is: true}]
#         outcome: "sub-account"
#     otherwise: "main-account"
#     bindsFollowers: true
package handbook.mlt.policies["where-a-gardens-donations-are-held"]

import rego.v1

# METADATA
# title: "Where a garden’s donations are held"
# description: >-
#   A garden’s donations are held the first of these that applies:
#
#   (a) in its sub-account (Option A), if the garden
#   and MLT find a sub-account suitable;
#
#   (b) in MLT’s main account (Option B), in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "sub-account-suitable"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "where-a-gardens-donations-are-held"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# sub-account-suitable: whether the garden and MLT find a sub-account suitable;
# true or false
told_fact("sub-account-suitable") := input.facts["sub-account-suitable"] if {
	is_boolean(input.facts["sub-account-suitable"])
}

fact_pairs contains ["sub-account-suitable", value] if value := told_fact("sub-account-suitable")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["sub-account-suitable"] if not "sub-account-suitable" in told

# (a) in its sub-account (Option A), if the garden
#     and MLT find a sub-account suitable
fits contains "sub" if facts["sub-account-suitable"] == true

default first_fit := "main-account"

# The first case that fits is the answer, and otherwise the last.
first_fit := "sub-account" if {
	"sub" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"sub-account": "in its sub-account (Option A)", "main-account": "in MLT’s main account (Option B)"}
