# METADATA
# title: "Step six: replacing a garden group"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#step-six-replacing-a-garden-group"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "replacing-a-garden-group"
#     title: "Step six: replacing a garden group"
#     comments: "file://./comments.md#step-six-replacing-a-garden-group"
#     kind: "permission"
#     topic: "grievances"
#     subject: "The Board"
#     action: "replace a garden group with a new one"
#     facts:
#       - id: "private-club"
#         type: "yes-no"
#         label: "the group runs the garden as a private garden club"
#         negative: "the group runs it for the public"
#       - id: "failed-to-improve"
#         type: "yes-no"
#         label: "the group failed to improve"
#         negative: "the group improved"
#       - id: "gardeners-written-to"
#         type: "yes-no"
#         label: "every Gardener had a letter with the date, time,
#           place and rationale"
#         negative: "not every Gardener had a letter"
#       - id: "heard"
#         type: "yes-no"
#         label: "the group could respond at the meeting"
#         negative: "the group was not heard"
#     requirements:
#       - id: "club"
#         condition: {match: "all", tests: [{fact: "private-club", is: true}]}
#         reason: "Only a group running a private garden club."
#       - id: "failed"
#         condition:
#           match: "all"
#           tests: [{fact: "failed-to-improve", is: true}]
#         reason: "Only when it failed to improve."
#       - id: "written"
#         condition:
#           match: "all"
#           tests: [{fact: "gardeners-written-to", is: true}]
#         reason: "Every Gardener gets a letter with the rationale."
#       - id: "heard"
#         condition: {match: "all", tests: [{fact: "heard", is: true}]}
#         reason: "The group can respond at the meeting."
#     bindsFollowers: true
package handbook.mlt.policies["replacing-a-garden-group"]

import rego.v1

# METADATA
# title: "Step six: replacing a garden group"
# description: >-
#   The Board may replace a garden group with a new one only
#   if all of these are true:
#
#   (a) the group runs the garden as a private garden club;
#
#   (b) the group failed to improve;
#
#   (c) every Gardener had a letter with the date, time, place and rationale;
#
#   (d) the group could respond at the meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "private-club"
#     - "failed-to-improve"
#     - "gardeners-written-to"
#     - "heard"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "replacing-a-garden-group"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# private-club: whether the group runs the garden as a private garden club;
# true or false
# failed-to-improve: whether the group failed to improve; true or false
# gardeners-written-to: whether every Gardener had a letter with the date, time,
# place and rationale; true or false
# heard: whether the group could respond at the meeting; true or false
told_fact("private-club") := input.facts["private-club"] if is_boolean(input.facts["private-club"])

told_fact("failed-to-improve") := input.facts["failed-to-improve"] if is_boolean(input.facts["failed-to-improve"])

told_fact("gardeners-written-to") := input.facts["gardeners-written-to"] if {
	is_boolean(input.facts["gardeners-written-to"])
}

told_fact("heard") := input.facts.heard if is_boolean(input.facts.heard)

fact_pairs contains [id, value] if {
	some id in ["private-club", "failed-to-improve", "gardeners-written-to", "heard"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["private-club", "failed-to-improve", "gardeners-written-to", "heard"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the group runs the garden as a private garden club
met contains "club" if facts["private-club"] == true

# (b) the group failed to improve
met contains "failed" if facts["failed-to-improve"] == true

# (c) every Gardener had a letter with the date, time, place and rationale
met contains "written" if facts["gardeners-written-to"] == true

# (d) the group could respond at the meeting
met contains "heard" if facts.heard == true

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
#     club: "Only a group running a private garden club."
#     failed: "Only when it failed to improve."
#     written: "Every Gardener gets a letter with the rationale."
#     heard: "The group can respond at the meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"replacing-a-garden-group": {
		"says": "Replace a garden group with a new one",
		"outcome": "board",
		"label": "the Board",
		"authority": "board",
	},
}
