# METADATA
# title: "Renewing a license"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#renewing-a-license"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "renewing-a-license"
#     title: "Renewing a license"
#     comments: "file://./comments.md#renewing-a-license"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A license renewal"
#     verb: "is"
#     action: "offered in time"
#     facts:
#       - id: "days-before-expiry"
#         type: "number"
#         label: "the time between sending the new license
#           and the old one ending"
#         unit: "days"
#     requirements:
#       - id: "sixty-days"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-before-expiry"
#               compare: "at-least"
#               to: {number: 60}
#         reason: "A group offered a renewal gets the new license at least 60
#           days before the old one ends."
#     standard: "membership.fairgarden.org/policies/renewal"
#     bindsFollowers: true
package handbook.mlt.policies["renewing-a-license"]

import rego.v1

# METADATA
# title: "Renewing a license"
# description: >-
#   A license renewal is offered in time only if the time between sending the
#   new license and the old one ending is at least 60 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "days-before-expiry"
#   standard: "membership.fairgarden.org/policies/renewal"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "membership.fairgarden.org/policies/renewal"
#       - "renewing-a-license"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# days-before-expiry: the time between sending the new license
# and the old one ending; a number of days
told_fact("days-before-expiry") := input.facts["days-before-expiry"] if is_number(input.facts["days-before-expiry"])

fact_pairs contains ["days-before-expiry", value] if value := told_fact("days-before-expiry")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["days-before-expiry"] if not "days-before-expiry" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between sending the new license and the old one ending is at
#     least 60 days
met contains "sixty-days" if facts["days-before-expiry"] >= 60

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
#     "sixty-days": "A group offered a renewal gets the new license at least 60
#       days before the old one ends."
reason_words := said.custom.reason_words if said := rego.metadata.rule()
