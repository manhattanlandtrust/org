# METADATA
# title: "A quorum of the Member Gardens"
# description: "Nothing is decided for all of MLT’s gardens by a few of them."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-quorum-of-the-member-gardens"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "members-meeting-quorum"
#     title: "A quorum of the Member Gardens"
#     comments: "file://./comments.md#a-quorum-of-the-member-gardens"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A meeting of the Members"
#     verb: "is"
#     action: "quorate"
#     facts:
#       - id: "members-present"
#         type: "number"
#         label: "the number of Member Gardens present through their
#           Representative or Alternate"
#       - id: "voting-members"
#         type: "number"
#         label: "the number of Member Gardens"
#     requirements:
#       - id: "majority-present"
#         condition:
#           match: "all"
#           tests:
#             - fact: "members-present"
#               compare: "more-than"
#               to:
#                 share: {numerator: 1, denominator: 2, of: "voting-members"}
#         reason: "A majority of the Member Gardens have to be present,
#           through their Representative or Alternate.
#           Those present adjourn until there are."
#     standard: "meetings.fairgarden.org/policies/quorum"
#     covers: "deciding"
package handbook.mlt.policies["members-meeting-quorum"]

import rego.v1

# METADATA
# title: "A quorum of the Member Gardens"
# description: >-
#   A meeting of the Members is quorate only if the number of Member Gardens
#   present through their Representative or Alternate is more than 50% of the
#   Member Gardens.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "members-present"
#     - "voting-members"
#   standard: "meetings.fairgarden.org/policies/quorum"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# members-present: the number of Member Gardens present through their
# Representative or Alternate; a number
# voting-members: the number of Member Gardens; a number
told_fact("members-present") := input.facts["members-present"] if is_number(input.facts["members-present"])

told_fact("voting-members") := input.facts["voting-members"] if is_number(input.facts["voting-members"])

fact_pairs contains [id, value] if {
	some id in ["members-present", "voting-members"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["members-present", "voting-members"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of Member Gardens present through their Representative
#     or Alternate is more than 50% of the Member Gardens
met contains "majority-present" if hundredths(facts["members-present"]) * 2 > 1 * hundredths(facts["voting-members"])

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
#     "majority-present": "A majority of the Member Gardens have to be present,
#       through their Representative or Alternate.
#       Those present adjourn until there are."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
