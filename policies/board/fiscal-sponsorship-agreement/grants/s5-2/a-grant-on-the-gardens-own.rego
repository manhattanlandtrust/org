# METADATA
# title: "A grant on the garden’s own"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-grant-on-the-gardens-own"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-grant-on-the-gardens-own"
#     title: "A grant on the garden’s own"
#     comments: "file://./comments.md#a-grant-on-the-gardens-own"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden"
#     action: "apply for a grant on its own"
#     facts:
#       - id: "needs-501c3"
#         type: "yes-no"
#         label: "the grant needs MLT’s 501(c)(3) status"
#         negative: "the funder allows a one-time fiscal sponsorship with the
#           garden directly"
#       - id: "mlt-notified"
#         type: "yes-no"
#         label: "the garden told MLT"
#         negative: "the garden did not tell MLT"
#     requirements:
#       - id: "direct"
#         condition: {match: "all", tests: [{fact: "needs-501c3", is: false}]}
#         reason: "One that needs MLT’s 501(c)(3) status goes through MLT."
#       - id: "notified"
#         condition: {match: "all", tests: [{fact: "mlt-notified", is: true}]}
#         reason: "The garden notifies MLT."
#     bindsFollowers: true
package handbook.mlt.policies["a-grant-on-the-gardens-own"]

import rego.v1

# METADATA
# title: "A grant on the garden’s own"
# description: >-
#   A garden may apply for a grant on its own only if all of these are true:
#
#   (a) the funder allows a one-time fiscal sponsorship with the
#   garden directly;
#
#   (b) the garden told MLT.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "needs-501c3"
#     - "mlt-notified"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "a-grant-on-the-gardens-own"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# needs-501c3: whether the grant needs MLT’s 501(c)(3) status; true or false
# mlt-notified: whether the garden told MLT; true or false
told_fact("needs-501c3") := input.facts["needs-501c3"] if is_boolean(input.facts["needs-501c3"])

told_fact("mlt-notified") := input.facts["mlt-notified"] if is_boolean(input.facts["mlt-notified"])

fact_pairs contains [id, value] if {
	some id in ["needs-501c3", "mlt-notified"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["needs-501c3", "mlt-notified"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the funder allows a one-time fiscal sponsorship with the garden directly
met contains "direct" if facts["needs-501c3"] == false

# (b) the garden told MLT
met contains "notified" if facts["mlt-notified"] == true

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
#     direct: "One that needs MLT’s 501(c)(3) status goes through MLT."
#     notified: "The garden notifies MLT."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
