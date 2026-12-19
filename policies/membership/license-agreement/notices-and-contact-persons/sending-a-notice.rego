# METADATA
# title: "Sending a notice"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#sending-a-notice"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "sending-a-notice"
#     title: "Sending a notice"
#     comments: "file://./comments.md#sending-a-notice"
#     kind: "permission"
#     topic: "communications"
#     subject: "Correspondence about this Agreement"
#     verb: "is"
#     action: "sent as it should be"
#     facts:
#       - id: "about-violations-or-termination"
#         type: "yes-no"
#         label: "it is about violations, cure periods or termination"
#         negative: "it is about something else"
#       - id: "certified-mail"
#         type: "yes-no"
#         label: "it went by certified mail, return receipt"
#         negative: "it did not go by certified mail"
#       - id: "to-the-contact-persons"
#         type: "yes-no"
#         label: "it went to the contact persons and addresses listed"
#         negative: "it went to someone else"
#     requirements:
#       - id: "certified"
#         condition: {match: "all", tests: [{fact: "certified-mail", is: true}]}
#         unless:
#           match: "all"
#           tests: [{fact: "about-violations-or-termination", is: false}]
#         reason: "Notices of violations, cure periods
#           and termination go by certified mail."
#       - id: "contacts"
#         condition:
#           match: "all"
#           tests: [{fact: "to-the-contact-persons", is: true}]
#         reason: "It goes to the listed contact persons."
#     bindsFollowers: true
package handbook.mlt.policies["sending-a-notice"]

import rego.v1

# METADATA
# title: "Sending a notice"
# description: >-
#   Correspondence about this Agreement is sent as it should be only
#   if all of these are true:
#
#   (a) it went by certified mail, return receipt,
#   unless it is about something else;
#
#   (b) it went to the contact persons and addresses listed.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "communications"
#   facts:
#     - "about-violations-or-termination"
#     - "certified-mail"
#     - "to-the-contact-persons"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "sending-a-notice"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# about-violations-or-termination: whether it is about violations,
# cure periods or termination; true or false
# certified-mail: whether it went by certified mail, return receipt;
# true or false
# to-the-contact-persons: whether it went to the contact persons
# and addresses listed; true or false
told_fact("about-violations-or-termination") := input.facts["about-violations-or-termination"] if {
	is_boolean(input.facts["about-violations-or-termination"])
}

told_fact("certified-mail") := input.facts["certified-mail"] if is_boolean(input.facts["certified-mail"])

told_fact("to-the-contact-persons") := input.facts["to-the-contact-persons"] if {
	is_boolean(input.facts["to-the-contact-persons"])
}

fact_pairs contains [id, value] if {
	some id in ["about-violations-or-termination", "certified-mail", "to-the-contact-persons"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["about-violations-or-termination", "certified-mail", "to-the-contact-persons"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it went by certified mail, return receipt, unless it is about
#     something else
met contains "certified" if facts["certified-mail"] == true

# (b) it went to the contact persons and addresses listed
met contains "contacts" if facts["to-the-contact-persons"] == true

# When (a) is not asked.
waived contains "certified" if facts["about-violations-or-termination"] == false

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     certified: "Notices of violations, cure periods
#       and termination go by certified mail."
#     contacts: "It goes to the listed contact persons."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
