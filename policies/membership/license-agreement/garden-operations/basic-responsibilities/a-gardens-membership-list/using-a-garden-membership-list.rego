# METADATA
# title: "Using a garden’s membership list"
# description: >-
#   So that every gardener hears of MLT’s meetings and activities,
#   and their details are used for nothing else.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#using-a-gardens-membership-list"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "using-a-garden-membership-list"
#     title: "Using a garden’s membership list"
#     comments: "file://./comments.md#using-a-gardens-membership-list"
#     kind: "permission"
#     topic: "records"
#     subject: "MLT"
#     action: "use a garden’s membership list for something"
#     facts:
#       - id: "for-notices"
#         type: "yes-no"
#         label: "it is to tell the members of MLT’s meetings and activities"
#         negative: "it is for something other than telling the members of MLT’s
#           meetings and activities"
#       - id: "group-approved"
#         type: "yes-no"
#         label: "the garden group approved it"
#         negative: "the garden group has not approved it"
#       - id: "board-approved"
#         type: "yes-no"
#         label: "MLT’s Board of Directors approved it"
#         negative: "MLT’s Board of Directors has not approved it"
#     requirements:
#       - id: "notices-only"
#         condition: {match: "all", tests: [{fact: "for-notices", is: true}]}
#         unless:
#           match: "all"
#           tests:
#             - {fact: "group-approved", is: true}
#             - {fact: "board-approved", is: true}
#         reason: "A garden’s membership list is only for telling its members of
#           MLT’s meetings and activities, unless the garden group
#           and the Board both approve another use."
#     standard: "documents.fairgarden.org/policies/membership-list"
#     bindsFollowers: true
package handbook.mlt.policies["using-a-garden-membership-list"]

import rego.v1

# METADATA
# title: "Using a garden’s membership list"
# description: >-
#   MLT may use a garden’s membership list for something only
#   if it is to tell the members of MLT’s meetings and activities,
#   unless all of these are true:
#     (i) the garden group approved it;
#     (ii) MLT’s Board of Directors approved it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "records"
#   facts:
#     - "for-notices"
#     - "group-approved"
#     - "board-approved"
#   standard: "documents.fairgarden.org/policies/membership-list"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "documents.fairgarden.org/policies/membership-list"
#       - "using-a-garden-membership-list"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# for-notices: whether it is to tell the members of MLT’s meetings
# and activities; true or false
# group-approved: whether the garden group approved it; true or false
# board-approved: whether MLT’s Board of Directors approved it; true or false
told_fact("for-notices") := input.facts["for-notices"] if is_boolean(input.facts["for-notices"])

told_fact("group-approved") := input.facts["group-approved"] if is_boolean(input.facts["group-approved"])

told_fact("board-approved") := input.facts["board-approved"] if is_boolean(input.facts["board-approved"])

fact_pairs contains [id, value] if {
	some id in ["for-notices", "group-approved", "board-approved"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["for-notices", "group-approved", "board-approved"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is to tell the members of MLT’s meetings and activities,
#     unless all of these are true:
#       (i) the garden group approved it;
#       (ii) MLT’s Board of Directors approved it
met contains "notices-only" if facts["for-notices"] == true

# When (a) is not asked.
waived contains "notices-only" if {
	facts["group-approved"] == true
	facts["board-approved"] == true
}

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     "notices-only": "A garden’s membership list is only for telling its
#       members of MLT’s meetings and activities,
#       unless the garden group and the Board both approve another use."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
