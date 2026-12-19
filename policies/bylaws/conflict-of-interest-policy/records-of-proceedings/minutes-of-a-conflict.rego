# METADATA
# title: "Minutes of a conflict of interest"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#minutes-of-a-conflict-of-interest"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "minutes-of-a-conflict"
#     title: "Minutes of a conflict of interest"
#     comments: "file://./comments.md#minutes-of-a-conflict-of-interest"
#     kind: "permission"
#     topic: "records"
#     subject: "The minutes of a meeting with a conflict of interest"
#     verb: "are"
#     action: "complete"
#     facts:
#       - id: "names-recorded"
#         type: "yes-no"
#         label: "they name who disclosed, or was found to have, an interest"
#         negative: "they do not name them"
#       - id: "interest-recorded"
#         type: "yes-no"
#         label: "they say what the interest was,
#           and what was done to decide whether it was a conflict"
#         negative: "they do not say what the interest was"
#       - id: "decision-recorded"
#         type: "yes-no"
#         label: "they record the decision, the discussion,
#           the alternatives and the votes"
#         negative: "they do not record the decision"
#       - id: "attendance-recorded"
#         type: "yes-no"
#         label: "they name who was there for the discussion and the votes"
#         negative: "they do not say who was there"
#     requirements:
#       - id: "names"
#         condition: {match: "all", tests: [{fact: "names-recorded", is: true}]}
#         reason: "Name who had the interest."
#       - id: "interest"
#         condition:
#           match: "all"
#           tests: [{fact: "interest-recorded", is: true}]
#         reason: "Say what the interest was."
#       - id: "decision"
#         condition:
#           match: "all"
#           tests: [{fact: "decision-recorded", is: true}]
#         reason: "Record the decision, the discussion and the votes."
#       - id: "attendance"
#         condition:
#           match: "all"
#           tests: [{fact: "attendance-recorded", is: true}]
#         reason: "Name who was there."
#     standard: "procedure.fairgarden.org/policies/conflict-records"
package handbook.mlt.policies["minutes-of-a-conflict"]

import rego.v1

# METADATA
# title: "Minutes of a conflict of interest"
# description: >-
#   The minutes of a meeting with a conflict of interest are complete only
#   if all of these are true:
#
#   (a) they name who disclosed, or was found to have, an interest;
#
#   (b) they say what the interest was, and what was done to decide whether it
#   was a conflict;
#
#   (c) they record the decision, the discussion,
#   the alternatives and the votes;
#
#   (d) they name who was there for the discussion and the votes.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "records"
#   facts:
#     - "names-recorded"
#     - "interest-recorded"
#     - "decision-recorded"
#     - "attendance-recorded"
#   standard: "procedure.fairgarden.org/policies/conflict-records"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# names-recorded: whether they name who disclosed, or was found to have,
# an interest; true or false
# interest-recorded: whether they say what the interest was,
# and what was done to decide whether it was a conflict; true or false
# decision-recorded: whether they record the decision, the discussion,
# the alternatives and the votes; true or false
# attendance-recorded: whether they name who was there for the discussion
# and the votes; true or false
told_fact("names-recorded") := input.facts["names-recorded"] if is_boolean(input.facts["names-recorded"])

told_fact("interest-recorded") := input.facts["interest-recorded"] if is_boolean(input.facts["interest-recorded"])

told_fact("decision-recorded") := input.facts["decision-recorded"] if is_boolean(input.facts["decision-recorded"])

told_fact("attendance-recorded") := input.facts["attendance-recorded"] if is_boolean(input.facts["attendance-recorded"])

fact_pairs contains [id, value] if {
	some id in ["names-recorded", "interest-recorded", "decision-recorded", "attendance-recorded"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["names-recorded", "interest-recorded", "decision-recorded", "attendance-recorded"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they name who disclosed, or was found to have, an interest
met contains "names" if facts["names-recorded"] == true

# (b) they say what the interest was, and what was done to decide whether it was
#     a conflict
met contains "interest" if facts["interest-recorded"] == true

# (c) they record the decision, the discussion, the alternatives and the votes
met contains "decision" if facts["decision-recorded"] == true

# (d) they name who was there for the discussion and the votes
met contains "attendance" if facts["attendance-recorded"] == true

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
#     names: "Name who had the interest."
#     interest: "Say what the interest was."
#     decision: "Record the decision, the discussion and the votes."
#     attendance: "Name who was there."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
