# METADATA
# title: "What a decision of the Members takes"
# description: >-
#   The more a decision changes MLT for good, the more of the Member Gardens
#   it takes.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-a-decision-of-the-members-takes"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-the-members-decide"
#     title: "What a decision of the Members takes"
#     comments: "file://./comments.md#what-a-decision-of-the-members-takes"
#     kind: "choice"
#     topic: "voting"
#     lead: "At a meeting of the Members with a quorum, it takes"
#     facts:
#       - id: "matter"
#         type: "choice"
#         label: "what is being decided"
#         choices:
#           - id: "electing-directors"
#             label: "electing the Directors"
#           - id: "selling-land"
#             label: "selling land MLT owns"
#           - id: "judicial-dissolution"
#             label: "petitioning for MLT to be dissolved by a court"
#           - id: "amending"
#             label: "amending the certificate of incorporation or these bylaws"
#           - id: "resale-formula"
#             label: "setting or changing the resale formula"
#           - id: "disposing-assets"
#             label: "disposing of all, or nearly all, of MLT’s assets"
#           - id: "merger"
#             label: "a plan of merger"
#           - id: "dissolution"
#             label: "a plan to dissolve MLT without a court"
#           - id: "revoking-dissolution"
#             label: "revoking a voluntary dissolution"
#           - id: "other"
#             label: "anything else"
#     outcomes:
#       - id: "majority"
#         label: "a majority of the votes cast"
#       - id: "two-thirds"
#         label: "two-thirds of the votes cast, and at least as many votes for
#           it as make a quorum"
#     cases:
#       - id: "lasting"
#         condition:
#           match: "all"
#           tests:
#             - fact: "matter"
#               among:
#                 - "amending"
#                 - "resale-formula"
#                 - "disposing-assets"
#                 - "merger"
#                 - "dissolution"
#                 - "revoking-dissolution"
#         outcome: "two-thirds"
#     otherwise: "majority"
#     standard: "meetings.fairgarden.org/policies/decision-threshold"
#     covers: "deciding"
package handbook.mlt.policies["what-the-members-decide"]

import rego.v1

# METADATA
# title: "What a decision of the Members takes"
# description: >-
#   At a meeting of the Members with a quorum, it takes the first of these
#   that applies:
#
#   (a) two-thirds of the votes cast, and at least as many votes for it as make
#   a quorum, if what is being decided is amending the certificate of
#   incorporation or these bylaws, setting or changing the resale formula,
#   disposing of all, or nearly all, of MLT’s assets, a plan of merger,
#   a plan to dissolve MLT without a court, or revoking a voluntary dissolution;
#
#   (b) a majority of the votes cast, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "voting"
#   facts:
#     - "matter"
#   standard: "meetings.fairgarden.org/policies/decision-threshold"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# matter: what is being decided; one of electing-directors, selling-land,
# judicial-dissolution, amending, resale-formula, disposing-assets, merger,
# dissolution, revoking-dissolution, other
told_fact("matter") := input.facts.matter if {
	is_string(input.facts.matter)
	input.facts.matter in {
		"electing-directors",
		"selling-land",
		"judicial-dissolution",
		"amending",
		"resale-formula",
		"disposing-assets",
		"merger",
		"dissolution",
		"revoking-dissolution",
		"other",
	}
}

fact_pairs contains ["matter", value] if value := told_fact("matter")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["matter"] if not "matter" in told

# (a) two-thirds of the votes cast, and at least as many votes for it as make a
#     quorum, if what is being decided is amending the certificate of
#     incorporation or these bylaws, setting or changing the resale formula,
#     disposing of all, or nearly all, of MLT’s assets, a plan of merger,
#     a plan to dissolve MLT without a court, or revoking a
#     voluntary dissolution
fits contains "lasting" if {
	facts.matter in {"amending", "resale-formula", "disposing-assets", "merger", "dissolution", "revoking-dissolution"}
}

default first_fit := "majority"

# The first case that fits is the answer, and otherwise the last.
first_fit := "two-thirds" if {
	"lasting" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"majority": "a majority of the votes cast",
	"two-thirds": "two-thirds of the votes cast, and at least as many votes for it as make a quorum",
}
