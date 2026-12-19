# METADATA
# title: "Step one: an informal conversation"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#step-one-an-informal-conversation"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "an-informal-conversation"
#     title: "Step one: an informal conversation"
#     comments: "file://./comments.md#step-one-an-informal-conversation"
#     kind: "permission"
#     topic: "grievances"
#     subject: "Step One"
#     verb: "is"
#     action: "done"
#     facts:
#       - id: "spoke-with-contact"
#         type: "yes-no"
#         label: "MLT spoke, in person or by phone,
#           with the group’s chairperson or contact person"
#         negative: "nobody spoke with the group"
#       - id: "discussed-improvements"
#         type: "yes-no"
#         label: "they discussed the reason and the improvements the group
#           must make"
#         negative: "they did not discuss what the group must improve"
#     requirements:
#       - id: "spoke"
#         condition:
#           match: "all"
#           tests: [{fact: "spoke-with-contact", is: true}]
#         reason: "MLT speaks informally with the group’s chair or contact."
#       - id: "discussed"
#         condition:
#           match: "all"
#           tests: [{fact: "discussed-improvements", is: true}]
#         reason: "They discuss the improvements the group must make."
#     bindsFollowers: true
package handbook.mlt.policies["an-informal-conversation"]

import rego.v1

# METADATA
# title: "Step one: an informal conversation"
# description: >-
#   Step One is done only if all of these are true:
#
#   (a) MLT spoke, in person or by phone, with the group’s chairperson
#   or contact person;
#
#   (b) they discussed the reason and the improvements the group must make.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "spoke-with-contact"
#     - "discussed-improvements"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "an-informal-conversation"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# spoke-with-contact: whether MLT spoke, in person or by phone,
# with the group’s chairperson or contact person; true or false
# discussed-improvements: whether they discussed the reason
# and the improvements the group must make; true or false
told_fact("spoke-with-contact") := input.facts["spoke-with-contact"] if is_boolean(input.facts["spoke-with-contact"])

told_fact("discussed-improvements") := input.facts["discussed-improvements"] if {
	is_boolean(input.facts["discussed-improvements"])
}

fact_pairs contains [id, value] if {
	some id in ["spoke-with-contact", "discussed-improvements"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["spoke-with-contact", "discussed-improvements"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT spoke, in person or by phone, with the group’s chairperson
#     or contact person
met contains "spoke" if facts["spoke-with-contact"] == true

# (b) they discussed the reason and the improvements the group must make
met contains "discussed" if facts["discussed-improvements"] == true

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
#     spoke: "MLT speaks informally with the group’s chair or contact."
#     discussed: "They discuss the improvements the group must make."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
