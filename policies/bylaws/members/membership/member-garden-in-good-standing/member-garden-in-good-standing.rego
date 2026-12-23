# METADATA
# title: "A Member Garden in good standing"
# description: >-
#   Only a Member Garden in good standing has the powers,
#   rights and responsibilities of a member of MLT, and a vote.
#   The Board of Directors decides whether one is, by these.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-member-garden-in-good-standing"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "member-garden-in-good-standing"
#     title: "A Member Garden in good standing"
#     comments: "file://./comments.md#a-member-garden-in-good-standing"
#     kind: "permission"
#     topic: "membership"
#     subject: "A Member Garden"
#     verb: "is"
#     action: "in good standing"
#     facts:
#       - id: "follows-rules"
#         type: "yes-no"
#         label: "the garden complies with the bylaws,
#           policies and rules of MLT"
#         negative: "the garden does not comply with the bylaws,
#           policies and rules of MLT"
#       - id: "agreement-kept"
#         type: "yes-no"
#         label: "the garden has signed the Garden License Agreement
#           and complies with it"
#         negative: "the garden has not signed the Garden License Agreement,
#           or does not comply with it"
#       - id: "takes-part"
#         type: "yes-no"
#         label: "the garden attends and takes part in MLT’s meetings,
#           the Annual Meeting and committee meetings among them"
#         negative: "the garden does not attend or take part in MLT’s meetings"
#       - id: "dues-paid"
#         type: "yes-no"
#         label: "the garden has paid the dues the Board of Directors has set"
#         negative: "the garden has not paid the dues the Board of Directors
#           has set"
#       - id: "meets-additional-criteria"
#         type: "yes-no"
#         label: "the Member Garden meets the Board’s additional criteria"
#         negative: "the Member Garden does not meet the Board’s
#           additional criteria"
#         policy: "the-boards-criteria-for-good-standing"
#     requirements:
#       - id: "complies"
#         condition: {match: "all", tests: [{fact: "follows-rules", is: true}]}
#         reason: "A Member Garden has to comply with MLT’s bylaws,
#           policies and rules."
#       - id: "licensed"
#         condition: {match: "all", tests: [{fact: "agreement-kept", is: true}]}
#         reason: "A Member Garden has to sign the Garden License Agreement,
#           and comply with it."
#       - id: "takes-part"
#         condition: {match: "all", tests: [{fact: "takes-part", is: true}]}
#         reason: "A Member Garden has to attend
#           and take part in MLT’s meetings."
#       - id: "dues"
#         condition: {match: "all", tests: [{fact: "dues-paid", is: true}]}
#         reason: "A Member Garden has to pay the dues the Board of Directors
#           has set."
#       - id: "meets-additional-criteria"
#         condition:
#           match: "all"
#           tests: [{fact: "meets-additional-criteria", is: true}]
#         reason: "The Board may set more, which have to be met too."
#     standard: "membership.fairgarden.org/policies/good-standing"
#     setBy:
#       - "the-boards-criteria-for-good-standing"
#       - "the-boards-schedule-of-dues"
#       - "the-license-and-its-fees"
#     covers: "good-standing"
package handbook.mlt.policies["member-garden-in-good-standing"]

import data.handbook.mlt.policies["the-boards-criteria-for-good-standing"] as the_boards_criteria_for_good_standing
import rego.v1

# METADATA
# title: "A Member Garden in good standing"
# description: >-
#   A Member Garden is in good standing only if all of these are true:
#
#   (a) the garden complies with the bylaws, policies and rules of MLT;
#
#   (b) the garden has signed the Garden License Agreement and complies with it;
#
#   (c) the garden attends and takes part in MLT’s meetings,
#   the Annual Meeting and committee meetings among them;
#
#   (d) the garden has paid the dues the Board of Directors has set;
#
#   (e) the Member Garden meets the Board’s additional criteria.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "follows-rules"
#     - "agreement-kept"
#     - "takes-part"
#     - "dues-paid"
#     - "meets-additional-criteria"
#   answered_by:
#     meets-additional-criteria: "the-boards-criteria-for-good-standing"
#   standard: "membership.fairgarden.org/policies/good-standing"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# follows-rules: whether the garden complies with the bylaws,
# policies and rules of MLT; true or false
# agreement-kept: whether the garden has signed the Garden License Agreement
# and complies with it; true or false
# takes-part: whether the garden attends and takes part in MLT’s meetings,
# the Annual Meeting and committee meetings among them; true or false
# dues-paid: whether the garden has paid the dues the Board of Directors has
# set; true or false
# meets-additional-criteria: whether the Member Garden meets the Board’s
# additional criteria; true or false
told_fact("follows-rules") := input.facts["follows-rules"] if is_boolean(input.facts["follows-rules"])

told_fact("agreement-kept") := input.facts["agreement-kept"] if is_boolean(input.facts["agreement-kept"])

told_fact("takes-part") := input.facts["takes-part"] if is_boolean(input.facts["takes-part"])

told_fact("dues-paid") := input.facts["dues-paid"] if is_boolean(input.facts["dues-paid"])

told_fact("meets-additional-criteria") := input.facts["meets-additional-criteria"] if {
	is_boolean(input.facts["meets-additional-criteria"])
}

fact_pairs contains [id, value] if {
	some id in ["follows-rules", "agreement-kept", "takes-part", "dues-paid", "meets-additional-criteria"]
	value := told_fact(id)
}

# Not told: what the-boards-criteria-for-good-standing answers,
# asked with the same facts, when it has every one it needs.
fact_pairs contains ["meets-additional-criteria", the_boards_criteria_for_good_standing.decision.allow] if {
	not told_yes_no("meets-additional-criteria")
	count(the_boards_criteria_for_good_standing.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["follows-rules", "agreement-kept", "takes-part", "dues-paid", "meets-additional-criteria"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the garden complies with the bylaws, policies and rules of MLT
met contains "complies" if facts["follows-rules"] == true

# (b) the garden has signed the Garden License Agreement and complies with it
met contains "licensed" if facts["agreement-kept"] == true

# (c) the garden attends and takes part in MLT’s meetings,
#     the Annual Meeting and committee meetings among them
met contains "takes-part" if facts["takes-part"] == true

# (d) the garden has paid the dues the Board of Directors has set
met contains "dues" if facts["dues-paid"] == true

# (e) the Member Garden meets the Board’s additional criteria
met contains "meets-additional-criteria" if facts["meets-additional-criteria"] == true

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
#     complies: "A Member Garden has to comply with MLT’s bylaws,
#       policies and rules."
#     licensed: "A Member Garden has to sign the Garden License Agreement,
#       and comply with it."
#     "takes-part": "A Member Garden has to attend
#       and take part in MLT’s meetings."
#     dues: "A Member Garden has to pay the dues the Board of Directors
#       has set."
#     "meets-additional-criteria": "The Board may set more,
#       which have to be met too."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
