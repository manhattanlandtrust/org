# METADATA
# title: "Collecting donations online"
# description: >-
#   A donation through a website or app is made to MLT,
#   which has to know where its name is used and how the money reaches it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#collecting-donations-online"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "collecting-donations-online"
#     title: "Collecting donations online"
#     comments: "file://./comments.md#collecting-donations-online"
#     kind: "permission"
#     topic: "money"
#     subject: "The garden"
#     action: "ask for or collect donations through a website,
#       app or other online platform"
#     facts:
#       - id: "platform-approved"
#         type: "yes-no"
#         label: "MLT has approved that platform for the garden"
#         negative: "MLT has not approved that platform for the garden"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "all"
#           tests: [{fact: "platform-approved", is: true}]
#         reason: "MLT approves each platform first,
#           and says how donations through it are handled."
#     standard: "donations.fairgarden.org/policies/online-platforms"
#     bindsFollowers: true
package handbook.mlt.policies["collecting-donations-online"]

import rego.v1

# METADATA
# title: "Collecting donations online"
# description: >-
#   The garden may ask for or collect donations through a website,
#   app or other online platform only if MLT has approved
#   that platform for the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "platform-approved"
#   standard: "donations.fairgarden.org/policies/online-platforms"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "donations.fairgarden.org/policies/online-platforms"
#       - "collecting-donations-online"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# platform-approved: whether MLT has approved that platform for the garden;
# true or false
told_fact("platform-approved") := input.facts["platform-approved"] if is_boolean(input.facts["platform-approved"])

fact_pairs contains ["platform-approved", value] if value := told_fact("platform-approved")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["platform-approved"] if not "platform-approved" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT has approved that platform for the garden
met contains "approved" if facts["platform-approved"] == true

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
#     approved: "MLT approves each platform first,
#       and says how donations through it are handled."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
