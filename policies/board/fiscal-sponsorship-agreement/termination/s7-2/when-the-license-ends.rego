# METADATA
# title: "When the License Agreement ends"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#when-the-license-agreement-ends"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "when-the-license-ends"
#     title: "When the License Agreement ends"
#     comments: "file://./comments.md#when-the-license-agreement-ends"
#     kind: "choice"
#     topic: "money"
#     lead: "What happens to this Agreement is"
#     facts:
#       - id: "license-suspended-or-ended"
#         type: "yes-no"
#         label: "the garden’s License Agreement is suspended or terminated"
#         negative: "the garden’s License Agreement is in effect"
#     outcomes:
#       - {id: "may-end", label: "that MLT may suspend or terminate it"}
#       - {id: "continues", label: "that it continues"}
#     cases:
#       - id: "ended"
#         condition:
#           match: "all"
#           tests: [{fact: "license-suspended-or-ended", is: true}]
#         outcome: "may-end"
#     otherwise: "continues"
#     bindsFollowers: true
package handbook.mlt.policies["when-the-license-ends"]

import rego.v1

# METADATA
# title: "When the License Agreement ends"
# description: >-
#   What happens to this Agreement is the first of these that applies:
#
#   (a) that MLT may suspend or terminate it, if the garden’s License Agreement
#   is suspended or terminated;
#
#   (b) that it continues, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "license-suspended-or-ended"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "when-the-license-ends"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# license-suspended-or-ended: whether the garden’s License Agreement is
# suspended or terminated; true or false
told_fact("license-suspended-or-ended") := input.facts["license-suspended-or-ended"] if {
	is_boolean(input.facts["license-suspended-or-ended"])
}

fact_pairs contains ["license-suspended-or-ended", value] if value := told_fact("license-suspended-or-ended")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["license-suspended-or-ended"] if not "license-suspended-or-ended" in told

# (a) that MLT may suspend or terminate it, if the garden’s License Agreement is
#     suspended or terminated
fits contains "ended" if facts["license-suspended-or-ended"] == true

default first_fit := "continues"

# The first case that fits is the answer, and otherwise the last.
first_fit := "may-end" if {
	"ended" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"may-end": "that MLT may suspend or terminate it", "continues": "that it continues"}
