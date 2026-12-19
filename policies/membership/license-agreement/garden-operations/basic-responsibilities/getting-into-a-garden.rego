# METADATA
# title: "Getting into a garden"
# description: >-
#   A garden group trusts its members with the garden and its tools;
#   and the public is welcome when it is open.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#getting-into-a-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "getting-into-a-garden"
#     title: "Getting into a garden"
#     comments: "file://./comments.md#getting-into-a-garden"
#     kind: "permission"
#     topic: "spaces"
#     subject: "Someone"
#     action: "get into a garden"
#     facts:
#       - id: "is-member"
#         type: "yes-no"
#         label: "they are a member of the garden group"
#         negative: "they are not a member of the garden group"
#       - id: "during-open-hours"
#         type: "yes-no"
#         label: "the garden is open to the public"
#         negative: "the garden is closed to the public"
#     requirements:
#       - id: "member-or-open"
#         condition:
#           match: "any"
#           tests:
#             - {fact: "is-member", is: true}
#             - {fact: "during-open-hours", is: true}
#         reason: "Members get in at reasonable times;
#           anyone else while the garden is open to the public."
#     standard: "membership.fairgarden.org/policies/access"
#     bindsFollowers: true
package handbook.mlt.policies["getting-into-a-garden"]

import rego.v1

# METADATA
# title: "Getting into a garden"
# description: >-
#   Someone may get into a garden only if at least one of these is true:
#     (i) they are a member of the garden group;
#     (ii) the garden is open to the public.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "is-member"
#     - "during-open-hours"
#   standard: "membership.fairgarden.org/policies/access"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "membership.fairgarden.org/policies/access"
#       - "getting-into-a-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# is-member: whether they are a member of the garden group; true or false
# during-open-hours: whether the garden is open to the public; true or false
told_fact("is-member") := input.facts["is-member"] if is_boolean(input.facts["is-member"])

told_fact("during-open-hours") := input.facts["during-open-hours"] if is_boolean(input.facts["during-open-hours"])

fact_pairs contains [id, value] if {
	some id in ["is-member", "during-open-hours"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["is-member", "during-open-hours"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) they are a member of the garden group;
#       (ii) the garden is open to the public
met contains "member-or-open" if facts["is-member"] == true

met contains "member-or-open" if facts["during-open-hours"] == true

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
#     "member-or-open": "Members get in at reasonable times;
#       anyone else while the garden is open to the public."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
