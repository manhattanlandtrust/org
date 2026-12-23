# METADATA
# title: "Replacing a garden’s locks"
# description: >-
#   MLT can get in to its own land, and no group finds itself locked
#   out unasked.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#replacing-a-gardens-locks"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "replacing-a-gardens-locks"
#     title: "Replacing a garden’s locks"
#     comments: "file://./comments.md#replacing-a-gardens-locks"
#     kind: "permission"
#     topic: "grievances"
#     subject: "MLT"
#     action: "remove and replace a garden’s locks"
#     facts:
#       - id: "key-required"
#         type: "yes-no"
#         label: "the Board of Directors required the group to give MLT a key"
#         negative: "the Board never required a key"
#       - id: "key-not-given"
#         type: "yes-no"
#         label: "the group did not give it within a reasonable time"
#         negative: "the group gave the key, or its time is not up"
#       - id: "certified-letter-sent"
#         type: "yes-no"
#         label: "a certified letter saying so was sent to its chairperson
#           or contact person, return receipt requested"
#         negative: "no certified letter was sent"
#     requirements:
#       - id: "key-required"
#         condition: {match: "all", tests: [{fact: "key-required", is: true}]}
#         reason: "The Board of Directors may require the group to provide MLT
#           with a key to all garden gates, storage,
#           water systems and the like."
#       - id: "key-not-given"
#         condition: {match: "all", tests: [{fact: "key-not-given", is: true}]}
#         reason: "Locks are replaced only when the group fails to provide the
#           key within a reasonable time."
#       - id: "certified-letter-sent"
#         condition:
#           match: "all"
#           tests: [{fact: "certified-letter-sent", is: true}]
#         reason: "A certified letter, return receipt requested,
#           tells the group’s chairperson or contact person that MLT will remove
#           and replace the locks."
#     bindsFollowers: true
package handbook.mlt.policies["replacing-a-gardens-locks"]

import rego.v1

# METADATA
# title: "Replacing a garden’s locks"
# description: >-
#   MLT may remove and replace a garden’s locks only if all of these are true:
#
#   (a) the Board of Directors required the group to give MLT a key;
#
#   (b) the group did not give it within a reasonable time;
#
#   (c) a certified letter saying so was sent to its chairperson
#   or contact person, return receipt requested.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "key-required"
#     - "key-not-given"
#     - "certified-letter-sent"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "replacing-a-gardens-locks"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# key-required: whether the Board of Directors required the group to give MLT a
# key; true or false
# key-not-given: whether the group did not give it within a reasonable time;
# true or false
# certified-letter-sent: whether a certified letter saying
# so was sent to its chairperson or contact person, return receipt requested;
# true or false
told_fact("key-required") := input.facts["key-required"] if is_boolean(input.facts["key-required"])

told_fact("key-not-given") := input.facts["key-not-given"] if is_boolean(input.facts["key-not-given"])

told_fact("certified-letter-sent") := input.facts["certified-letter-sent"] if {
	is_boolean(input.facts["certified-letter-sent"])
}

fact_pairs contains [id, value] if {
	some id in ["key-required", "key-not-given", "certified-letter-sent"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["key-required", "key-not-given", "certified-letter-sent"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Board of Directors required the group to give MLT a key
met contains "key-required" if facts["key-required"] == true

# (b) the group did not give it within a reasonable time
met contains "key-not-given" if facts["key-not-given"] == true

# (c) a certified letter saying so was sent to its chairperson
#     or contact person, return receipt requested
met contains "certified-letter-sent" if facts["certified-letter-sent"] == true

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
#     "key-required": "The Board of Directors may require the group to provide
#       MLT with a key to all garden gates, storage,
#       water systems and the like."
#     "key-not-given": "Locks are replaced only when the group fails to provide
#       the key within a reasonable time."
#     "certified-letter-sent": "A certified letter, return receipt requested,
#       tells the group’s chairperson or contact person that MLT will remove
#       and replace the locks."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
