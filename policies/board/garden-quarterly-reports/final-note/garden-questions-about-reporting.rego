# METADATA
# title: "Questions about reporting"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#questions-about-reporting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-questions-about-reporting"
#     title: "Questions about reporting"
#     comments: "file://./comments.md#questions-about-reporting"
#     kind: "statement"
#     topic: "communications"
#     terms:
#       - id: "contact"
#         label: "How to reach them"
#         type: "text"
#         value: "[MLT Email] or [MLT Phone]"
#     bindsFollowers: true
package handbook.mlt.policies["garden-questions-about-reporting"]

import rego.v1

# METADATA
# title: "Questions about reporting"
# description: >-
#   Questions about these requirements go to MLT’s Financial Oversight
#   Representative, at [MLT Email] or [MLT Phone].
# entrypoint: true
# custom:
#   kind: statement
#   topic: "communications"
#   terms:
#     - "contact"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   Questions about these requirements go to MLT’s Financial Oversight
#   Representative, at [MLT Email] or [MLT Phone].
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# How to reach them
	"contact": "[MLT Email] or [MLT Phone]",
}
