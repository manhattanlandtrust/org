# METADATA
# title: "Which agreement controls"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#which-agreement-controls"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "which-agreement-controls"
#     title: "Which agreement controls"
#     comments: "file://./comments.md#which-agreement-controls"
#     kind: "choice"
#     topic: "other"
#     lead: "Where this Agreement and the License Agreement differ,
#       what controls is"
#     facts:
#       - id: "about-land-or-membership"
#         type: "yes-no"
#         label: "it is about land use or membership"
#         negative: "it is about something else"
#     outcomes:
#       - {id: "license", label: "the License Agreement"}
#       - {id: "sponsorship", label: "this Agreement"}
#     cases:
#       - id: "land"
#         condition:
#           match: "all"
#           tests: [{fact: "about-land-or-membership", is: true}]
#         outcome: "license"
#     otherwise: "sponsorship"
#     bindsFollowers: true
package handbook.mlt.policies["which-agreement-controls"]

import rego.v1

# METADATA
# title: "Which agreement controls"
# description: >-
#   Where this Agreement and the License Agreement differ,
#   what controls is the first of these that applies:
#
#   (a) the License Agreement, if it is about land use or membership;
#
#   (b) this Agreement, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "other"
#   facts:
#     - "about-land-or-membership"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "which-agreement-controls"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# about-land-or-membership: whether it is about land use or membership;
# true or false
told_fact("about-land-or-membership") := input.facts["about-land-or-membership"] if {
	is_boolean(input.facts["about-land-or-membership"])
}

fact_pairs contains ["about-land-or-membership", value] if value := told_fact("about-land-or-membership")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["about-land-or-membership"] if not "about-land-or-membership" in told

# (a) the License Agreement, if it is about land use or membership
fits contains "land" if facts["about-land-or-membership"] == true

default first_fit := "sponsorship"

# The first case that fits is the answer, and otherwise the last.
first_fit := "license" if {
	"land" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"license": "the License Agreement", "sponsorship": "this Agreement"}
