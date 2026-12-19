# METADATA
# title: "The Members acting without a meeting"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-members-acting-without-a-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-members-acting-without-a-meeting"
#     title: "The Members acting without a meeting"
#     comments: "file://./comments.md#the-members-acting-without-a-meeting"
#     kind: "permission"
#     topic: "voting"
#     subject: "An action of the Members without a meeting"
#     verb: "is"
#     action: "taken"
#     facts:
#       - id: "consenting"
#         type: "number"
#         label: "the number of Member Gardens that consented in writing,
#           or electronically"
#       - id: "eligible"
#         type: "number"
#         label: "the number of Member Gardens that may vote"
#       - id: "consents-kept"
#         type: "yes-no"
#         label: "each consent is signed, or can be told to come from
#           the garden"
#         negative: "some consents cannot be told to come from their garden"
#     requirements:
#       - id: "everyone"
#         condition:
#           match: "all"
#           tests:
#             - fact: "consenting"
#               compare: "at-least"
#               to: {fact: "eligible"}
#         reason: "Without a meeting, every Member Garden
#           that may vote consents."
#       - id: "kept"
#         condition: {match: "all", tests: [{fact: "consents-kept", is: true}]}
#         reason: "A written consent is signed; an electronic one can be told to
#           come from the garden."
#     covers: "deciding"
package handbook.mlt.policies["the-members-acting-without-a-meeting"]

import rego.v1

# METADATA
# title: "The Members acting without a meeting"
# description: >-
#   An action of the Members without a meeting is taken only
#   if all of these are true:
#
#   (a) the number of Member Gardens that consented in writing,
#   or electronically is at least the number of Member Gardens that may vote;
#
#   (b) each consent is signed, or can be told to come from the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "consenting"
#     - "eligible"
#     - "consents-kept"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# consenting: the number of Member Gardens that consented in writing,
# or electronically; a number
# eligible: the number of Member Gardens that may vote; a number
# consents-kept: whether each consent is signed, or can be told to come from the
# garden; true or false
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

# (a) the number of Member Gardens that consented in writing,
#     or electronically is at least the number of Member Gardens that may vote
met contains "everyone" if facts.consenting >= facts.eligible

# (b) each consent is signed, or can be told to come from the garden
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
#     everyone: "Without a meeting, every Member Garden that may vote consents."
#     kept: "A written consent is signed; an electronic one can be told to come
#       from the garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
