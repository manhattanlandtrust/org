# METADATA
# title: "A garden’s remaining funds"
# description: >-
#   Money given for a garden stays with charitable work for community gardening.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-gardens-remaining-funds"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-gardens-remaining-funds"
#     title: "A garden’s remaining funds"
#     comments: "file://./comments.md#a-gardens-remaining-funds"
#     kind: "choice"
#     topic: "money"
#     lead: "When fiscal sponsorship ends, what is held for a garden"
#     facts:
#       - id: "new-sponsor-or-charity"
#         type: "yes-no"
#         label: "the garden has 501(c)(3) status of its own,
#           or another qualified fiscal sponsor"
#         negative: "the garden has no charity or sponsor of its own"
#       - id: "fits-the-mission"
#         type: "yes-no"
#         label: "transferring it fits MLT’s mission and the law"
#         negative: "transferring it would not fit MLT’s mission or the law"
#     outcomes:
#       - id: "transferred"
#         label: "may go to the garden’s own 501(c)(3),
#           or its new fiscal sponsor"
#       - id: "kept"
#         label: "stays with MLT, for charitable purposes
#           that benefit community gardening"
#     cases:
#       - id: "transfer"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "new-sponsor-or-charity", is: true}
#             - {fact: "fits-the-mission", is: true}
#         outcome: "transferred"
#     otherwise: "kept"
#     standard: "finances.fairgarden.org/policies/remaining-funds"
#     bindsFollowers: true
package handbook.mlt.policies["a-gardens-remaining-funds"]

import rego.v1

# METADATA
# title: "A garden’s remaining funds"
# description: "When fiscal sponsorship ends, what is held for a garden the
#   first of these that applies:\n(a) may go to the garden’s own 501(c)(3),
#   or its new fiscal sponsor, if all of these are true:\n      (i) the garden
#   has 501(c)(3) status of its own, or another qualified fiscal
#   sponsor;\n      (ii) transferring it fits MLT’s mission
#   and the law;\n(b) stays with MLT, for charitable purposes
#   that benefit community gardening, in any other case."
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "new-sponsor-or-charity"
#     - "fits-the-mission"
#   standard: "finances.fairgarden.org/policies/remaining-funds"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/remaining-funds"
#       - "a-gardens-remaining-funds"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# new-sponsor-or-charity: whether the garden has 501(c)(3) status of its own,
# or another qualified fiscal sponsor; true or false
# fits-the-mission: whether transferring it fits MLT’s mission and the law;
# true or false
told_fact("new-sponsor-or-charity") := input.facts["new-sponsor-or-charity"] if {
	is_boolean(input.facts["new-sponsor-or-charity"])
}

told_fact("fits-the-mission") := input.facts["fits-the-mission"] if is_boolean(input.facts["fits-the-mission"])

fact_pairs contains [id, value] if {
	some id in ["new-sponsor-or-charity", "fits-the-mission"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["new-sponsor-or-charity", "fits-the-mission"]; not id in told]

# (a) may go to the garden’s own 501(c)(3), or its new fiscal sponsor,
#     if all of these are true:
#       (i) the garden has 501(c)(3) status of its own,
#           or another qualified fiscal sponsor;
#       (ii) transferring it fits MLT’s mission and the law
fits contains "transfer" if {
	facts["new-sponsor-or-charity"] == true
	facts["fits-the-mission"] == true
}

default first_fit := "kept"

# The first case that fits is the answer, and otherwise the last.
first_fit := "transferred" if {
	"transfer" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"transferred": "may go to the garden’s own 501(c)(3), or its new fiscal sponsor",
	"kept": "stays with MLT, for charitable purposes that benefit community gardening",
}
