# METADATA
# title: "After replacing a garden group"
# description: "A garden passes to its new group with nothing left unsettled."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#after-replacing-a-garden-group"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "after-replacing-a-garden-group"
#     title: "After replacing a garden group"
#     comments: "file://./comments.md#after-replacing-a-garden-group"
#     kind: "permission"
#     topic: "grievances"
#     subject: "The Board of Directors"
#     action: "change the locks, keep members of the old group out of the garden
#       or the new group, or take another action it determines"
#     facts:
#       - id: "board-voted"
#         type: "yes-no"
#         label: "it voted in favor of replacing the group"
#         negative: "it has not voted to replace the group"
#     requirements:
#       - id: "board-voted"
#         condition: {match: "all", tests: [{fact: "board-voted", is: true}]}
#         reason: "Only once the Board of Directors votes in favor of replacing
#           the group."
#     bindsFollowers: true
package handbook.mlt.policies["after-replacing-a-garden-group"]

import rego.v1

# METADATA
# title: "After replacing a garden group"
# description: >-
#   The Board of Directors may change the locks,
#   keep members of the old group out of the garden or the new group,
#   or take another action it determines only if it voted in favor of replacing
#   the group.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "board-voted"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "after-replacing-a-garden-group"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# board-voted: whether it voted in favor of replacing the group; true or false
told_fact("board-voted") := input.facts["board-voted"] if is_boolean(input.facts["board-voted"])

fact_pairs contains ["board-voted", value] if value := told_fact("board-voted")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["board-voted"] if not "board-voted" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it voted in favor of replacing the group
met contains "board-voted" if facts["board-voted"] == true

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
#     "board-voted": "Only once the Board of Directors votes in favor of
#       replacing the group."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
# METADATA
# custom:
#   responsibilities:
#     "after-replacing-a-garden-group":
#       says: "Change the locks, keep members of the old group out of the garden
#         or the new group, or take another action it determines"
#       outcome: "board"
#       label: "the Board of Directors"
#       authority: "board"
responsibilities := said.custom.responsibilities if said := rego.metadata.rule()
