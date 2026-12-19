# METADATA
# title: "An expense or purchase"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#an-expense-or-purchase"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-approving-an-expense-or-purchase"
#     title: "An expense or purchase"
#     comments: "file://./comments.md#an-expense-or-purchase"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s expense or purchase"
#     action: "go ahead"
#     facts:
#       - id: "needs-approval"
#         type: "yes-no"
#         label: "the FSA says it needs MLT’s approval"
#         negative: "the FSA lets the garden make it alone"
#       - id: "approved"
#         type: "yes-no"
#         label: "MLT approved it in writing first"
#         negative: "MLT has not approved it"
#     requirements:
#       - id: "approved"
#         condition: {match: "all", tests: [{fact: "approved", is: true}]}
#         unless: {match: "all", tests: [{fact: "needs-approval", is: false}]}
#         reason: "It needs MLT’s prior written approval."
#     bindsFollowers: true
package handbook.mlt.policies["garden-approving-an-expense-or-purchase"]

import rego.v1

# METADATA
# title: "An expense or purchase"
# description: >-
#   A garden’s expense or purchase may go ahead only
#   if MLT approved it in writing first, unless the FSA lets the garden make
#   it alone.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "needs-approval"
#     - "approved"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# needs-approval: whether the FSA says it needs MLT’s approval; true or false
# approved: whether MLT approved it in writing first; true or false
told_fact("needs-approval") := input.facts["needs-approval"] if is_boolean(input.facts["needs-approval"])

told_fact("approved") := input.facts.approved if is_boolean(input.facts.approved)

fact_pairs contains [id, value] if {
	some id in ["needs-approval", "approved"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["needs-approval", "approved"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT approved it in writing first, unless the FSA lets the garden make
#     it alone
met contains "approved" if facts.approved == true

# When (a) is not asked.
waived contains "approved" if facts["needs-approval"] == false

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
#   reason_words: {approved: "It needs MLT’s prior written approval."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()
