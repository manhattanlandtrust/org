# METADATA
# title: "The Board acting without a meeting"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-board-acting-without-a-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-board-acting-without-a-meeting"
#     title: "The Board acting without a meeting"
#     comments: "file://./comments.md#the-board-acting-without-a-meeting"
#     kind: "permission"
#     topic: "voting"
#     subject: "An action of the Board or a committee without a meeting"
#     verb: "is"
#     action: "taken"
#     facts:
#       - id: "consenting"
#         type: "number"
#         label: "the number of Directors, or committee members,
#           who consented in writing"
#       - id: "eligible"
#         type: "number"
#         label: "the number of Directors, or committee members"
#       - id: "consents-kept"
#         type: "yes-no"
#         label: "each consent is signed, or can be told to come from
#           the Director"
#         negative: "some consents cannot be told to come from their Director"
#     requirements:
#       - id: "everyone"
#         condition:
#           match: "all"
#           tests:
#             - fact: "consenting"
#               compare: "at-least"
#               to: {fact: "eligible"}
#         reason: "Every Director consents in writing."
#       - id: "kept"
#         condition: {match: "all", tests: [{fact: "consents-kept", is: true}]}
#         reason: "Each consent is signed, or can be told to come from
#           the Director."
#     standard: "meetings.fairgarden.org/policies/acting-without-a-meeting"
#     covers: "from-elsewhere"
package handbook.mlt.policies["the-board-acting-without-a-meeting"]

import rego.v1

# METADATA
# title: "The Board acting without a meeting"
# description: >-
#   An action of the Board or a committee without a meeting is taken only
#   if all of these are true:
#
#   (a) the number of Directors, or committee members,
#   who consented in writing is at least the number of Directors,
#   or committee members;
#
#   (b) each consent is signed, or can be told to come from the Director.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "consenting"
#     - "eligible"
#     - "consents-kept"
#   standard: "meetings.fairgarden.org/policies/acting-without-a-meeting"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# consenting: the number of Directors, or committee members,
# who consented in writing; a number
# eligible: the number of Directors, or committee members; a number
# consents-kept: whether each consent is signed, or can be told to come from the
# Director; true or false
told_fact("consenting") := input.facts.consenting if is_number(input.facts.consenting)

told_fact("eligible") := input.facts.eligible if is_number(input.facts.eligible)

told_fact("consents-kept") := input.facts["consents-kept"] if is_boolean(input.facts["consents-kept"])

fact_pairs contains [id, value] if {
	some id in ["consenting", "eligible", "consents-kept"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["consenting", "eligible", "consents-kept"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of Directors, or committee members,
#     who consented in writing is at least the number of Directors,
#     or committee members
met contains "everyone" if facts.consenting >= facts.eligible

# (b) each consent is signed, or can be told to come from the Director
met contains "kept" if facts["consents-kept"] == true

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
#     everyone: "Every Director consents in writing."
#     kept: "Each consent is signed, or can be told to come from the Director."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
