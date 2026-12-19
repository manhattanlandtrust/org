# METADATA
# title: "Step two: a formal discussion"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#step-two-a-formal-discussion"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-formal-discussion"
#     title: "Step two: a formal discussion"
#     comments: "file://./comments.md#step-two-a-formal-discussion"
#     kind: "permission"
#     topic: "grievances"
#     subject: "Step Two"
#     verb: "is"
#     action: "done"
#     facts:
#       - id: "letter-sent"
#         type: "yes-no"
#         label: "the Garden Operations and Maintenance Committee’s chair sent
#           the group’s chair or contact a letter explaining the situation"
#         negative: "no letter was sent"
#       - id: "discussion-followed"
#         type: "yes-no"
#         label: "a formal discussion followed, in person or by phone"
#         negative: "no discussion followed"
#     requirements:
#       - id: "letter"
#         condition: {match: "all", tests: [{fact: "letter-sent", is: true}]}
#         reason: "The committee’s chair sends a letter."
#       - id: "discussion"
#         condition:
#           match: "all"
#           tests: [{fact: "discussion-followed", is: true}]
#         reason: "A formal discussion follows."
#     bindsFollowers: true
package handbook.mlt.policies["a-formal-discussion"]

import rego.v1

# METADATA
# title: "Step two: a formal discussion"
# description: >-
#   Step Two is done only if all of these are true:
#
#   (a) the Garden Operations and Maintenance Committee’s chair sent the group’s
#   chair or contact a letter explaining the situation;
#
#   (b) a formal discussion followed, in person or by phone.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "letter-sent"
#     - "discussion-followed"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "a-formal-discussion"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# letter-sent: whether the Garden Operations and Maintenance Committee’s chair
# sent the group’s chair or contact a letter explaining the situation;
# true or false
# discussion-followed: whether a formal discussion followed,
# in person or by phone; true or false
told_fact("letter-sent") := input.facts["letter-sent"] if is_boolean(input.facts["letter-sent"])

told_fact("discussion-followed") := input.facts["discussion-followed"] if is_boolean(input.facts["discussion-followed"])

fact_pairs contains [id, value] if {
	some id in ["letter-sent", "discussion-followed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["letter-sent", "discussion-followed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Garden Operations and Maintenance Committee’s chair sent the group’s
#     chair or contact a letter explaining the situation
met contains "letter" if facts["letter-sent"] == true

# (b) a formal discussion followed, in person or by phone
met contains "discussion" if facts["discussion-followed"] == true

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
#     letter: "The committee’s chair sends a letter."
#     discussion: "A formal discussion follows."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
