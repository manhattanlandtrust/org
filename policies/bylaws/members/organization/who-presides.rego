# METADATA
# title: "Who presides"
# description: >-
#   Every meeting of the Members and of the Board has someone to run it,
#   in an order everyone knows.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-presides"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "who-presides"
#     title: "Who presides"
#     comments: "file://./comments.md#who-presides"
#     kind: "choice"
#     topic: "meetings"
#     lead: "A meeting of the Members or the Board is run by"
#     facts:
#       - id: "president-present"
#         type: "yes-no"
#         label: "the President is there"
#         negative: "the President is not there"
#       - id: "vice-president-present"
#         type: "yes-no"
#         label: "the Vice President is there"
#         negative: "the Vice President is not there"
#       - id: "treasurer-present"
#         type: "yes-no"
#         label: "the Treasurer is there"
#         negative: "the Treasurer is not there"
#       - id: "secretary-present"
#         type: "yes-no"
#         label: "the Secretary is there"
#         negative: "the Secretary is not there"
#     outcomes:
#       - id: "president"
#         label: "the President"
#       - id: "vice-president"
#         label: "the Vice President"
#       - id: "treasurer"
#         label: "the Treasurer"
#       - id: "secretary"
#         label: "the Secretary"
#       - id: "elected-chair"
#         label: "a chair elected at the start of the meeting"
#     cases:
#       - id: "president"
#         condition:
#           match: "all"
#           tests: [{fact: "president-present", is: true}]
#         outcome: "president"
#       - id: "vice-president"
#         condition:
#           match: "all"
#           tests: [{fact: "vice-president-present", is: true}]
#         outcome: "vice-president"
#       - id: "treasurer"
#         condition:
#           match: "all"
#           tests: [{fact: "treasurer-present", is: true}]
#         outcome: "treasurer"
#       - id: "secretary"
#         condition:
#           match: "all"
#           tests: [{fact: "secretary-present", is: true}]
#         outcome: "secretary"
#     otherwise: "elected-chair"
#     standard: "meetings.fairgarden.org/policies/presiding"
#     covers: "meetings"
package handbook.mlt.policies["who-presides"]

import rego.v1

# METADATA
# title: "Who presides"
# description: >-
#   A meeting of the Members or the Board is run by the first of these
#   that applies:
#
#   (a) the President, if the President is there;
#
#   (b) the Vice President, if the Vice President is there;
#
#   (c) the Treasurer, if the Treasurer is there;
#
#   (d) the Secretary, if the Secretary is there;
#
#   (e) a chair elected at the start of the meeting, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "meetings"
#   facts:
#     - "president-present"
#     - "vice-president-present"
#     - "treasurer-present"
#     - "secretary-present"
#   standard: "meetings.fairgarden.org/policies/presiding"
decision := {"outcome": outcome, "label": label, "missing": missing, "authority": authority}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# president-present: whether the President is there; true or false
# vice-president-present: whether the Vice President is there; true or false
# treasurer-present: whether the Treasurer is there; true or false
# secretary-present: whether the Secretary is there; true or false
told_fact("president-present") := input.facts["president-present"] if is_boolean(input.facts["president-present"])

told_fact("vice-president-present") := input.facts["vice-president-present"] if {
	is_boolean(input.facts["vice-president-present"])
}

told_fact("treasurer-present") := input.facts["treasurer-present"] if is_boolean(input.facts["treasurer-present"])

told_fact("secretary-present") := input.facts["secretary-present"] if is_boolean(input.facts["secretary-present"])

fact_pairs contains [id, value] if {
	some id in ["president-present", "vice-president-present", "treasurer-present", "secretary-present"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["president-present", "vice-president-present", "treasurer-present", "secretary-present"]
	not id in told
]

# (a) the President, if the President is there
fits contains "president" if facts["president-present"] == true

# (b) the Vice President, if the Vice President is there
fits contains "vice-president" if facts["vice-president-present"] == true

# (c) the Treasurer, if the Treasurer is there
fits contains "treasurer" if facts["treasurer-present"] == true

# (d) the Secretary, if the Secretary is there
fits contains "secretary" if facts["secretary-present"] == true

default first_fit := "elected-chair"

# The first case that fits is the answer, and otherwise the last.
first_fit := "president" if {
	"president" in fits
} else := "vice-president" if {
	"vice-president" in fits
} else := "treasurer" if {
	"treasurer" in fits
} else := "secretary" if {
	"secretary" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"president": "the President",
	"vice-president": "the Vice President",
	"treasurer": "the Treasurer",
	"secretary": "the Secretary",
	"elected-chair": "a chair elected at the start of the meeting",
}

default authority := null

authority := authorities[outcome]

# The role that has the authority, for each that is one:
# the name it is assigned by. Or the policy that says.
authorities := {"president": "position:president", "treasurer": "position:treasurer", "secretary": "position:secretary"}

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"who-presides": {
		"says": "Who presides",
		"outcome": "who-presides",
		"label": "whoever “Who presides” says",
		"authority": "policy:who-presides",
	},
}
