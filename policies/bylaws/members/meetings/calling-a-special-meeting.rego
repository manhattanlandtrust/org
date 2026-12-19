# METADATA
# title: "Calling a special meeting of the Members"
# description: >-
#   Two Directors, an officer, or a tenth of the gardens can bring the Members
#   together between annual meetings.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#calling-a-special-meeting-of-the-members"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "calling-a-special-meeting"
#     title: "Calling a special meeting of the Members"
#     comments: "file://./comments.md#calling-a-special-meeting-of-the-members"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A special meeting of the Members"
#     action: "be called"
#     facts:
#       - id: "directors-calling"
#         type: "number"
#         label: "the number of Directors calling it"
#       - id: "officer-calling"
#         type: "yes-no"
#         label: "an officer calls it"
#         negative: "no officer calls it"
#       - id: "members-demanding"
#         type: "number"
#         label: "the number of Member Gardens that signed a written demand to
#           the Secretary"
#       - id: "voting-members"
#         type: "number"
#         label: "the number of Member Gardens that may vote"
#     requirements:
#       - id: "called"
#         condition:
#           match: "any"
#           tests:
#             - fact: "directors-calling"
#               compare: "at-least"
#               to: {number: 2}
#             - fact: "officer-calling"
#               is: true
#             - fact: "members-demanding"
#               compare: "at-least"
#               to:
#                 share: {numerator: 1, denominator: 10, of: "voting-members"}
#         reason: "Two Directors, an officer, or a written demand from a tenth
#           of the gardens that may vote calls a special meeting."
#     standard: "meetings.fairgarden.org/policies/special-meetings"
#     covers: "meetings"
package handbook.mlt.policies["calling-a-special-meeting"]

import rego.v1

# METADATA
# title: "Calling a special meeting of the Members"
# description: "A special meeting of the Members may be called only
#   if at least one of these is true:\n  (i) the number of Directors calling it
#   is at least 2;\n  (ii) an officer calls it;\n  (iii) the number of Member
#   Gardens that signed a written demand to the Secretary is at least 10% of the
#   Member Gardens that may vote."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "directors-calling"
#     - "officer-calling"
#     - "members-demanding"
#     - "voting-members"
#   standard: "meetings.fairgarden.org/policies/special-meetings"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# directors-calling: the number of Directors calling it; a number
# officer-calling: whether an officer calls it; true or false
# members-demanding: the number of Member Gardens
# that signed a written demand to the Secretary; a number
# voting-members: the number of Member Gardens that may vote; a number
told_fact("directors-calling") := input.facts["directors-calling"] if is_number(input.facts["directors-calling"])

told_fact("officer-calling") := input.facts["officer-calling"] if is_boolean(input.facts["officer-calling"])

told_fact("members-demanding") := input.facts["members-demanding"] if is_number(input.facts["members-demanding"])

told_fact("voting-members") := input.facts["voting-members"] if is_number(input.facts["voting-members"])

fact_pairs contains [id, value] if {
	some id in ["directors-calling", "officer-calling", "members-demanding", "voting-members"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["directors-calling", "officer-calling", "members-demanding", "voting-members"]
	not id in told
]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) the number of Directors calling it is at least 2;
#       (ii) an officer calls it;
#       (iii) the number of Member Gardens that signed a written demand to the
#             Secretary is at least 10% of the Member Gardens that may vote
met contains "called" if facts["directors-calling"] >= 2

met contains "called" if facts["officer-calling"] == true

met contains "called" if hundredths(facts["members-demanding"]) * 10 >= 1 * hundredths(facts["voting-members"])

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
#     called: "Two Directors, an officer, or a written demand from a tenth of
#       the gardens that may vote calls a special meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
