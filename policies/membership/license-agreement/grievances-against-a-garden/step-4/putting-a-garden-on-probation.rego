# METADATA
# title: "Step four: probation"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#step-four-probation"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "putting-a-garden-on-probation"
#     title: "Step four: probation"
#     comments: "file://./comments.md#step-four-probation"
#     kind: "permission"
#     topic: "grievances"
#     subject: "The Board"
#     action: "put a garden group on probation"
#     facts:
#       - id: "improved-in-time"
#         type: "yes-no"
#         label: "the group improved within the time the committee set"
#         negative: "the group did not improve within the time the
#           committee set"
#       - id: "members-written-to"
#         type: "yes-no"
#         label: "every member of the group had a letter with the date, time,
#           place and reasons"
#         negative: "not every member had a letter"
#       - id: "member-gardens-told"
#         type: "yes-no"
#         label: "every Member Garden was told of the vote first"
#         negative: "the Member Gardens were not told"
#       - id: "heard"
#         type: "yes-no"
#         label: "the group could be heard before the vote"
#         negative: "the group was not heard"
#     requirements:
#       - id: "not-improved"
#         condition:
#           match: "all"
#           tests: [{fact: "improved-in-time", is: false}]
#         reason: "Only when the group did not improve in time."
#       - id: "written"
#         condition:
#           match: "all"
#           tests: [{fact: "members-written-to", is: true}]
#         reason: "Every member of the group gets a letter."
#       - id: "told"
#         condition:
#           match: "all"
#           tests: [{fact: "member-gardens-told", is: true}]
#         reason: "Every Member Garden is told of the vote."
#       - id: "heard"
#         condition: {match: "all", tests: [{fact: "heard", is: true}]}
#         reason: "The group is heard before the vote."
#     bindsFollowers: true
package handbook.mlt.policies["putting-a-garden-on-probation"]

import rego.v1

# METADATA
# title: "Step four: probation"
# description: >-
#   The Board may put a garden group on probation only if all of these are true:
#
#   (a) the group did not improve within the time the committee set;
#
#   (b) every member of the group had a letter with the date, time,
#   place and reasons;
#
#   (c) every Member Garden was told of the vote first;
#
#   (d) the group could be heard before the vote.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "improved-in-time"
#     - "members-written-to"
#     - "member-gardens-told"
#     - "heard"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "putting-a-garden-on-probation"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# improved-in-time: whether the group improved within the time the committee
# set; true or false
# members-written-to: whether every member of the group had a letter with the
# date, time, place and reasons; true or false
# member-gardens-told: whether every Member Garden was told of the vote first;
# true or false
# heard: whether the group could be heard before the vote; true or false
told_fact("improved-in-time") := input.facts["improved-in-time"] if is_boolean(input.facts["improved-in-time"])

told_fact("members-written-to") := input.facts["members-written-to"] if is_boolean(input.facts["members-written-to"])

told_fact("member-gardens-told") := input.facts["member-gardens-told"] if is_boolean(input.facts["member-gardens-told"])

told_fact("heard") := input.facts.heard if is_boolean(input.facts.heard)

fact_pairs contains [id, value] if {
	some id in ["improved-in-time", "members-written-to", "member-gardens-told", "heard"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["improved-in-time", "members-written-to", "member-gardens-told", "heard"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the group did not improve within the time the committee set
met contains "not-improved" if facts["improved-in-time"] == false

# (b) every member of the group had a letter with the date, time,
#     place and reasons
met contains "written" if facts["members-written-to"] == true

# (c) every Member Garden was told of the vote first
met contains "told" if facts["member-gardens-told"] == true

# (d) the group could be heard before the vote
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
#     "not-improved": "Only when the group did not improve in time."
#     written: "Every member of the group gets a letter."
#     told: "Every Member Garden is told of the vote."
#     heard: "The group is heard before the vote."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"putting-a-garden-on-probation": {
		"says": "Put a garden group on probation",
		"outcome": "board",
		"label": "the Board",
		"authority": "board",
	},
}
