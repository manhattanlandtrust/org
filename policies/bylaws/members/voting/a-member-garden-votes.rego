# METADATA
# title: "A Member Garden’s vote"
# description: >-
#   One garden, one vote: each Member Garden in good standing is heard through
#   the gardener it elected to speak for it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-member-gardens-vote"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-member-garden-votes"
#     title: "A Member Garden’s vote"
#     comments: "file://./comments.md#a-member-gardens-vote"
#     kind: "permission"
#     topic: "voting"
#     subject: "A Member Garden"
#     action: "vote at a meeting of the Members"
#     facts:
#       - id: "in-good-standing"
#         type: "yes-no"
#         label: "the Member Garden is in good standing"
#         negative: "the Member Garden is not in good standing"
#         policy: "member-garden-in-good-standing"
#       - id: "present"
#         type: "yes-no"
#         label: "the garden is present at the meeting in person"
#         negative: "the garden is not present at the meeting in person"
#       - id: "through-representative"
#         type: "yes-no"
#         label: "whoever votes for it is its elected Representative
#           or Alternate"
#         negative: "whoever would vote for it is not its elected Representative
#           or Alternate"
#     requirements:
#       - id: "good-standing"
#         condition:
#           match: "all"
#           tests: [{fact: "in-good-standing", is: true}]
#         reason: "Only a Member Garden in good standing votes."
#       - id: "present"
#         condition: {match: "all", tests: [{fact: "present", is: true}]}
#         reason: "A Member Garden votes in person, at the meeting."
#       - id: "representative"
#         condition:
#           match: "all"
#           tests: [{fact: "through-representative", is: true}]
#         reason: "A Member Garden votes through the Representative
#           or Alternate it elected."
#     standard: "membership.fairgarden.org/policies/voting"
#     covers: "deciding"
package handbook.mlt.policies["a-member-garden-votes"]

import data.handbook.mlt.policies["member-garden-in-good-standing"] as member_garden_in_good_standing
import rego.v1

# METADATA
# title: "A Member Garden’s vote"
# description: >-
#   A Member Garden may vote at a meeting of the Members only
#   if all of these are true:
#
#   (a) the Member Garden is in good standing;
#
#   (b) the garden is present at the meeting in person;
#
#   (c) whoever votes for it is its elected Representative or Alternate.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "in-good-standing"
#     - "present"
#     - "through-representative"
#   answered_by:
#     in-good-standing: "member-garden-in-good-standing"
#   standard: "membership.fairgarden.org/policies/voting"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-good-standing: whether the Member Garden is in good standing; true or false
# present: whether the garden is present at the meeting in person; true or false
# through-representative: whether whoever votes for it is its elected
# Representative or Alternate; true or false
told_fact("in-good-standing") := input.facts["in-good-standing"] if is_boolean(input.facts["in-good-standing"])

told_fact("present") := input.facts.present if is_boolean(input.facts.present)

told_fact("through-representative") := input.facts["through-representative"] if {
	is_boolean(input.facts["through-representative"])
}

fact_pairs contains [id, value] if {
	some id in ["in-good-standing", "present", "through-representative"]
	value := told_fact(id)
}

# Not told: what member-garden-in-good-standing answers,
# asked with the same facts, when it has every one it needs.
fact_pairs contains ["in-good-standing", member_garden_in_good_standing.decision.allow] if {
	not told_yes_no("in-good-standing")
	count(member_garden_in_good_standing.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["in-good-standing", "present", "through-representative"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Member Garden is in good standing
met contains "good-standing" if facts["in-good-standing"] == true

# (b) the garden is present at the meeting in person
met contains "present" if facts.present == true

# (c) whoever votes for it is its elected Representative or Alternate
met contains "representative" if facts["through-representative"] == true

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
#     "good-standing": "Only a Member Garden in good standing votes."
#     present: "A Member Garden votes in person, at the meeting."
#     representative: "A Member Garden votes through the Representative
#       or Alternate it elected."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
