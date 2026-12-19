# METADATA
# title: "The main account on the form"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-main-account-on-the-form"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-main-account-on-the-form"
#     title: "The main account on the form"
#     comments: "file://./comments.md#the-main-account-on-the-form"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden under Option B"
#     verb: "is"
#     action: "as the form says"
#     facts:
#       - id: "through-mlt"
#         type: "yes-no"
#         label: "all its transactions flow through MLT’s main account"
#         negative: "it has signers of its own"
#     requirements:
#       - id: "through-mlt"
#         condition: {match: "all", tests: [{fact: "through-mlt", is: true}]}
#         reason: "All transactions flow through MLT’s main account."
#     bindsFollowers: true
package handbook.mlt.policies["the-main-account-on-the-form"]

import rego.v1

# METADATA
# title: "The main account on the form"
# description: >-
#   A garden under Option B is as the form says only
#   if all its transactions flow through MLT’s main account.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "through-mlt"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# through-mlt: whether all its transactions flow through MLT’s main account;
# true or false
told_fact("through-mlt") := input.facts["through-mlt"] if is_boolean(input.facts["through-mlt"])

fact_pairs contains ["through-mlt", value] if value := told_fact("through-mlt")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["through-mlt"] if not "through-mlt" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) all its transactions flow through MLT’s main account
met contains "through-mlt" if facts["through-mlt"] == true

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
#     "through-mlt": "All transactions flow through MLT’s main account."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
