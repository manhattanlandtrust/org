# METADATA
# title: "Keeping a garden up"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#keeping-a-garden-up"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "keeping-a-garden-up"
#     title: "Keeping a garden up"
#     comments: "file://./comments.md#keeping-a-garden-up"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A garden"
#     verb: "is"
#     action: "kept up"
#     facts:
#       - id: "kept-clean"
#         type: "yes-no"
#         label: "the garden and its sidewalk are clean and safe, free of trash,
#           debris, snow and ice"
#         negative: "the garden or its sidewalk is not clean and safe"
#       - id: "plants-cared-for"
#         type: "yes-no"
#         label: "its trees, plants and beds are cared for"
#         negative: "its plants are neglected"
#       - id: "repairs-reported"
#         type: "yes-no"
#         label: "MLT has been told of every major repair or hazard"
#         negative: "a major repair or hazard has not been reported"
#     requirements:
#       - id: "clean"
#         condition: {match: "all", tests: [{fact: "kept-clean", is: true}]}
#         reason: "Keep the garden and its sidewalk clean and safe."
#       - id: "plants"
#         condition:
#           match: "all"
#           tests: [{fact: "plants-cared-for", is: true}]
#         reason: "Care for the trees, plants and beds."
#       - id: "repairs"
#         condition:
#           match: "all"
#           tests: [{fact: "repairs-reported", is: true}]
#         reason: "Tell MLT of major repairs and hazards."
#     standard: "operations.fairgarden.org/policies/upkeep"
#     bindsFollowers: true
package handbook.mlt.policies["keeping-a-garden-up"]

import rego.v1

# METADATA
# title: "Keeping a garden up"
# description: >-
#   A garden is kept up only if all of these are true:
#
#   (a) the garden and its sidewalk are clean and safe, free of trash, debris,
#   snow and ice;
#
#   (b) its trees, plants and beds are cared for;
#
#   (c) MLT has been told of every major repair or hazard.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "kept-clean"
#     - "plants-cared-for"
#     - "repairs-reported"
#   standard: "operations.fairgarden.org/policies/upkeep"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "operations.fairgarden.org/policies/upkeep"
#       - "keeping-a-garden-up"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# kept-clean: whether the garden and its sidewalk are clean and safe,
# free of trash, debris, snow and ice; true or false
# plants-cared-for: whether its trees, plants and beds are cared for;
# true or false
# repairs-reported: whether MLT has been told of every major repair or hazard;
# true or false
told_fact("kept-clean") := input.facts["kept-clean"] if is_boolean(input.facts["kept-clean"])

told_fact("plants-cared-for") := input.facts["plants-cared-for"] if is_boolean(input.facts["plants-cared-for"])

told_fact("repairs-reported") := input.facts["repairs-reported"] if is_boolean(input.facts["repairs-reported"])

fact_pairs contains [id, value] if {
	some id in ["kept-clean", "plants-cared-for", "repairs-reported"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["kept-clean", "plants-cared-for", "repairs-reported"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the garden and its sidewalk are clean and safe, free of trash, debris,
#     snow and ice
met contains "clean" if facts["kept-clean"] == true

# (b) its trees, plants and beds are cared for
met contains "plants" if facts["plants-cared-for"] == true

# (c) MLT has been told of every major repair or hazard
met contains "repairs" if facts["repairs-reported"] == true

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     clean: "Keep the garden and its sidewalk clean and safe."
#     plants: "Care for the trees, plants and beds."
#     repairs: "Tell MLT of major repairs and hazards."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
