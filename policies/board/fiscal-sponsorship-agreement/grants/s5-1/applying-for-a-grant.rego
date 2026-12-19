# METADATA
# title: "Applying for a grant"
# description: >-
#   MLT applies for grants that need a 501(c)(3) for all its gardens together,
#   and gardens that apply on their own do not compete with that by surprise.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#applying-for-a-grant"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "applying-for-a-grant"
#     title: "Applying for a grant"
#     comments: "file://./comments.md#applying-for-a-grant"
#     kind: "choice"
#     topic: "money"
#     lead: "A grant application is made by"
#     facts:
#       - id: "needs-501c3"
#         type: "yes-no"
#         label: "the grant needs a 501(c)(3) to apply"
#         negative: "the grant does not need a 501(c)(3)"
#       - id: "uses-sponsor-name"
#         type: "yes-no"
#         label: "the application uses MLT’s name"
#         negative: "the application does not use MLT’s name"
#     outcomes:
#       - id: "mlt"
#         label: "MLT, for its network of gardens"
#       - id: "garden-with-approval"
#         label: "the garden, with MLT’s written approval first"
#       - id: "garden-telling-mlt"
#         label: "the garden, telling MLT"
#     cases:
#       - id: "charity-only"
#         condition: {match: "all", tests: [{fact: "needs-501c3", is: true}]}
#         outcome: "mlt"
#       - id: "in-mlts-name"
#         condition:
#           match: "all"
#           tests: [{fact: "uses-sponsor-name", is: true}]
#         outcome: "garden-with-approval"
#     otherwise: "garden-telling-mlt"
#     standard: "finances.fairgarden.org/policies/grants"
#     bindsFollowers: true
package handbook.mlt.policies["applying-for-a-grant"]

import rego.v1

# METADATA
# title: "Applying for a grant"
# description: >-
#   A grant application is made by the first of these that applies:
#
#   (a) MLT, for its network of gardens, if the grant needs a 501(c)(3)
#   to apply;
#
#   (b) the garden, with MLT’s written approval first,
#   if the application uses MLT’s name;
#
#   (c) the garden, telling MLT, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "needs-501c3"
#     - "uses-sponsor-name"
#   standard: "finances.fairgarden.org/policies/grants"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/grants"
#       - "applying-for-a-grant"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# needs-501c3: whether the grant needs a 501(c)(3) to apply; true or false
# uses-sponsor-name: whether the application uses MLT’s name; true or false
told_fact("needs-501c3") := input.facts["needs-501c3"] if is_boolean(input.facts["needs-501c3"])

told_fact("uses-sponsor-name") := input.facts["uses-sponsor-name"] if is_boolean(input.facts["uses-sponsor-name"])

fact_pairs contains [id, value] if {
	some id in ["needs-501c3", "uses-sponsor-name"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["needs-501c3", "uses-sponsor-name"]; not id in told]

# (a) MLT, for its network of gardens, if the grant needs a 501(c)(3) to apply
fits contains "charity-only" if facts["needs-501c3"] == true

# (b) the garden, with MLT’s written approval first,
#     if the application uses MLT’s name
fits contains "in-mlts-name" if facts["uses-sponsor-name"] == true

default first_fit := "garden-telling-mlt"

# The first case that fits is the answer, and otherwise the last.
first_fit := "mlt" if {
	"charity-only" in fits
} else := "garden-with-approval" if {
	"in-mlts-name" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"mlt": "MLT, for its network of gardens",
	"garden-with-approval": "the garden, with MLT’s written approval first",
	"garden-telling-mlt": "the garden, telling MLT",
}
