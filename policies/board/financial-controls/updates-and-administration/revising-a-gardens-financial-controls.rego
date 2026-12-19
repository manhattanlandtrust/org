# METADATA
# title: "Revising a garden’s financial controls"
# description: >-
#   The Executive Committee keeps a garden’s controls current;
#   the whole Board approves the first form, and decides what is referred to it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#revising-a-gardens-financial-controls"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "revising-a-gardens-financial-controls"
#     title: "Revising a garden’s financial controls"
#     comments: "file://./comments.md#revising-a-gardens-financial-controls"
#     kind: "choice"
#     topic: "money"
#     lead: "A garden’s financial controls are decided by"
#     facts:
#       - id: "first-form"
#         type: "yes-no"
#         label: "it is the garden’s first form"
#         negative: "it revises a form the garden has"
#       - id: "member-objects"
#         type: "yes-no"
#         label: "the garden objects to the revision"
#         negative: "the garden does not object"
#       - id: "significant"
#         type: "yes-no"
#         label: "the Executive Committee thinks it significant"
#         negative: "the Executive Committee does not think it significant"
#       - id: "referred"
#         type: "yes-no"
#         label: "the change was referred to the full Board"
#         negative: "the change was not referred to the Board"
#     outcomes:
#       - {id: "board", label: "the full Board of Directors"}
#       - {id: "executive-committee", label: "MLT’s Executive Committee"}
#     cases:
#       - id: "first"
#         condition: {match: "all", tests: [{fact: "first-form", is: true}]}
#         outcome: "board"
#       - id: "objected"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "member-objects", is: true}
#             - {fact: "referred", is: true}
#         outcome: "board"
#       - id: "significant"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "significant", is: true}
#             - {fact: "referred", is: true}
#         outcome: "board"
#     otherwise: "executive-committee"
#     standard: "finances.fairgarden.org/policies/controls-revisions"
#     bindsFollowers: true
package handbook.mlt.policies["revising-a-gardens-financial-controls"]

import rego.v1

# METADATA
# title: "Revising a garden’s financial controls"
# description: >-
#   A garden’s financial controls are decided by the first of these
#   that applies:
#
#   (a) the full Board of Directors, if it is the garden’s first form;
#
#   (b) the full Board of Directors, if all of these are true:
#         (i) the garden objects to the revision;
#         (ii) the change was referred to the full Board;
#   (c) the full Board of Directors, if all of these are true:
#         (i) the Executive Committee thinks it significant;
#         (ii) the change was referred to the full Board;
#   (d) MLT’s Executive Committee, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "money"
#   facts:
#     - "first-form"
#     - "member-objects"
#     - "significant"
#     - "referred"
#   standard: "finances.fairgarden.org/policies/controls-revisions"
#   binds_followers: true
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# first-form: whether it is the garden’s first form; true or false
# member-objects: whether the garden objects to the revision; true or false
# significant: whether the Executive Committee thinks it significant;
# true or false
# referred: whether the change was referred to the full Board; true or false
told_fact("first-form") := input.facts["first-form"] if is_boolean(input.facts["first-form"])

told_fact("member-objects") := input.facts["member-objects"] if is_boolean(input.facts["member-objects"])

told_fact("significant") := input.facts.significant if is_boolean(input.facts.significant)

told_fact("referred") := input.facts.referred if is_boolean(input.facts.referred)

fact_pairs contains [id, value] if {
	some id in ["first-form", "member-objects", "significant", "referred"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["first-form", "member-objects", "significant", "referred"]; not id in told]

# (a) the full Board of Directors, if it is the garden’s first form
fits contains "first" if facts["first-form"] == true

# (b) the full Board of Directors, if all of these are true:
#       (i) the garden objects to the revision;
#       (ii) the change was referred to the full Board
fits contains "objected" if {
	facts["member-objects"] == true
	facts.referred == true
}

# (c) the full Board of Directors, if all of these are true:
#       (i) the Executive Committee thinks it significant;
#       (ii) the change was referred to the full Board
fits contains "significant" if {
	facts.significant == true
	facts.referred == true
}

default first_fit := "executive-committee"

# The first case that fits is the answer, and otherwise the last.
first_fit := "board" if {
	"first" in fits
} else := "board" if {
	"objected" in fits
} else := "board" if {
	"significant" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {"board": "the full Board of Directors", "executive-committee": "MLT’s Executive Committee"}
