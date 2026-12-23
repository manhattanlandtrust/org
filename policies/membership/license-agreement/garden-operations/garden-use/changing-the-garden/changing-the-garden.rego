# METADATA
# title: "Changing the garden"
# description: >-
#   The land is protected for good, and MLT answers for what is built on it.
#   Small things are the garden group’s to decide;
#   lasting or risky ones are reviewed first.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#changing-the-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "changing-the-garden"
#     title: "Changing the garden"
#     comments: "file://./comments.md#changing-the-garden"
#     kind: "choice"
#     topic: "spaces"
#     lead: "A change to a garden is approved by"
#     facts:
#       - id: "change"
#         type: "choice"
#         label: "the change"
#         choices:
#           - id: "construction"
#             label: "new construction: a casita, fence, path, patio, mural,
#               permanent artwork, shed or gazebo"
#           - id: "utilities"
#             label: "putting in water, electricity or another utility"
#           - id: "altering-a-structure"
#             label: "taking down or substantially changing a structure
#               that is there"
#           - id: "new-pond"
#             label: "a new pond or pool"
#           - id: "tree"
#             label: "cutting down a tree"
#           - id: "contractors"
#             label: "construction companies, contractors
#               or construction workers coming in,
#               or working from the garden’s sidewalk"
#           - id: "scaffolding"
#             label: "scaffolding hung over the garden from a building next
#               to it"
#           - id: "furnishing"
#             label: "raised beds, tables, chairs, benches,
#               trellises or ornaments"
#       - id: "tree-height"
#         type: "number"
#         label: "the height of the tree"
#         unit: "feet"
#     outcomes:
#       - id: "garden-operations"
#         label: "MLT’s Garden Operations Committee, before it is done"
#       - id: "mlt-in-writing"
#         label: "MLT, in writing, before it is done"
#       - id: "mlt-leadership"
#         label: "MLT’s Executive Director or President, in writing,
#           before anyone comes in"
#       - id: "garden-group"
#         label: "the garden group itself"
#     cases:
#       - id: "building"
#         condition:
#           match: "all"
#           tests: [{fact: "change", among: ["construction", "utilities"]}]
#         outcome: "garden-operations"
#       - id: "tall-tree"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "change", among: ["tree"]}
#             - {fact: "tree-height", compare: "more-than", to: {number: 20}}
#         outcome: "garden-operations"
#       - id: "structures"
#         condition:
#           match: "all"
#           tests:
#             - fact: "change"
#               among: ["altering-a-structure", "new-pond", "scaffolding"]
#         outcome: "mlt-in-writing"
#       - id: "contractors"
#         condition:
#           match: "all"
#           tests: [{fact: "change", among: ["contractors"]}]
#         outcome: "mlt-leadership"
#     otherwise: "garden-group"
#     standard: "operations.fairgarden.org/policies/space-changes"
#     bindsFollowers: true
package handbook.mlt.policies["changing-the-garden"]

import rego.v1

# METADATA
# title: "Changing the garden"
# description: >-
#   A change to a garden is approved by the first of these that applies:
#
#   (a) MLT’s Garden Operations Committee, before it is done,
#   if the change is new construction: a casita, fence, path, patio, mural,
#   permanent artwork, shed or gazebo or putting in water,
#   electricity or another utility;
#
#   (b) MLT’s Garden Operations Committee, before it is done,
#   if all of these are true:
#         (i) the change is cutting down a tree;
#         (ii) the height of the tree is more than 20 feet;
#   (c) MLT, in writing, before it is done, if the change is taking down
#   or substantially changing a structure that is there, a new pond or pool,
#   or scaffolding hung over the garden from a building next to it;
#
#   (d) MLT’s Executive Director or President, in writing,
#   before anyone comes in, if the change is construction companies,
#   contractors or construction workers coming in,
#   or working from the garden’s sidewalk;
#
#   (e) the garden group itself, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "spaces"
#   facts:
#     - "change"
#     - "tree-height"
#   standard: "operations.fairgarden.org/policies/space-changes"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "operations.fairgarden.org/policies/space-changes"
#       - "changing-the-garden"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# change: the change; one of construction, utilities, altering-a-structure,
# new-pond, tree, contractors, scaffolding, furnishing
# tree-height: the height of the tree; a number of feet
told_fact("change") := input.facts.change if {
	is_string(input.facts.change)
	input.facts.change in {
		"construction",
		"utilities",
		"altering-a-structure",
		"new-pond",
		"tree",
		"contractors",
		"scaffolding",
		"furnishing",
	}
}

told_fact("tree-height") := input.facts["tree-height"] if is_number(input.facts["tree-height"])

fact_pairs contains [id, value] if {
	some id in ["change", "tree-height"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["change", "tree-height"]; not id in told]

# (a) MLT’s Garden Operations Committee, before it is done,
#     if the change is new construction: a casita, fence, path, patio, mural,
#     permanent artwork, shed or gazebo or putting in water,
#     electricity or another utility
fits contains "building" if facts.change in {"construction", "utilities"}

# (b) MLT’s Garden Operations Committee, before it is done,
#     if all of these are true:
#       (i) the change is cutting down a tree;
#       (ii) the height of the tree is more than 20 feet
fits contains "tall-tree" if {
	facts.change == "tree"
	facts["tree-height"] > 20
}

# (c) MLT, in writing, before it is done, if the change is taking down
#     or substantially changing a structure that is there, a new pond or pool,
#     or scaffolding hung over the garden from a building next to it
fits contains "structures" if facts.change in {"altering-a-structure", "new-pond", "scaffolding"}

# (d) MLT’s Executive Director or President, in writing, before anyone comes in,
#     if the change is construction companies, contractors
#     or construction workers coming in, or working from the garden’s sidewalk
fits contains "contractors" if facts.change == "contractors"

default first_fit := "garden-group"

# The first case that fits is the answer, and otherwise the last.
first_fit := "garden-operations" if {
	"building" in fits
} else := "garden-operations" if {
	"tall-tree" in fits
} else := "mlt-in-writing" if {
	"structures" in fits
} else := "mlt-leadership" if {
	"contractors" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"garden-operations": "MLT’s Garden Operations Committee, before it is done",
	"mlt-in-writing": "MLT, in writing, before it is done",
	"mlt-leadership": "MLT’s Executive Director or President, in writing, before anyone comes in",
	"garden-group": "the garden group itself",
}
