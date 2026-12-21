# METADATA
# title: "The checklist"
# custom:
#   checklist:
#     local:
#       - id: "garden-membership-rules"
#         title: "Who may join, and how"
#         asks: "What are your members responsible for,
#           and how do you accept new members?"
#         place: "bylaws"
#         starter: "who-belongs"
#       - id: "garden-keys"
#         title: "Keys to the garden"
#         asks: "How do you give out keys and combinations,
#           and what happens when one is misused?"
#         place: "pnp"
#         starter: "keys"
#       - id: "garden-petty-cash"
#         title: "Petty cash"
#         asks: "How much petty cash do you keep, what may it be spent on,
#           who keeps it, and how often is it refilled?"
#         place: "pnp"
#       - id: "garden-donation-boxes"
#         title: "Donation boxes"
#         asks: "Do you use fixed or portable donation boxes,
#           and who watches them at events?"
#         place: "pnp"
#       - id: "garden-small-expenses"
#         title: "Small expenses"
#         asks: "What may officers approve without a vote,
#           and what goes to a garden meeting?"
#         place: "pnp"
#         starter: "spending-money"
#       - id: "garden-misused-funds"
#         title: "Spending beyond the budget"
#         asks: "When a member spends more than was budgeted,
#           or on something the garden does not need, who covers it,
#           and who decides?"
#         place: "pnp"
#       - id: "garden-meetings"
#         title: "Your garden’s meetings"
#         asks: "When do your members meet through the season,
#           who may take part, and how many make a quorum?"
#         place: "bylaws"
#         starter: "regular-meetings"
#       - id: "garden-executive"
#         title: "Your executive committee"
#         asks: "What does your executive committee decide, and the members?
#           How are its members nominated, and replaced?"
#         place: "bylaws"
#         starter: "executive-body"
#       - id: "garden-trial-membership"
#         title: "Trying membership out"
#         asks: "How does a newcomer try membership out, with a sponsor,
#           before the members vote them in, and
#           when do they become a full member?"
#         place: "bylaws"
#         starter: "joining-on-trial"
#       - id: "garden-members-share"
#         title: "Each member’s share"
#         asks: "What does each member give through the season:
#           open hours, work, meetings, a committee?
#           What happens to one who falls behind?"
#         place: "pnp"
#         starter: "doing-ones-share"
#       - id: "garden-plots"
#         title: "Plots and beds"
#         asks: "Who may have a plot or a bed, in what order,
#           what keeping one up takes, and when it goes back?"
#         place: "pnp"
#         starter: "sharing-a-resource"
#       - id: "garden-discipline"
#         title: "When a rule is broken"
#         asks: "What happens when a member breaks a rule,
#           and how is a suspension appealed?"
#         place: "pnp"
#         starter: "steps-of-discipline"
#       - id: "garden-hours"
#         title: "Closing time"
#         asks: "When is the garden open to the public,
#           when does it go quiet and close, and who locks up?"
#         place: "pnp"
#         starter: "closing-time"
#       - id: "garden-grounds"
#         title: "Rules for the grounds"
#         asks: "What does the garden allow, what happens to things left in it,
#           and who agrees to planting in shared ground?"
#         place: "pnp"
#         starter: "the-grounds"
#       - id: "garden-projects"
#         title: "Projects"
#         asks: "How is a project beyond the garden’s everyday upkeep proposed,
#           and who approves it?"
#         place: "pnp"
#         starter: "projects"
#       - id: "garden-food"
#         title: "Food"
#         asks: "Who may serve food to the public in the garden,
#           and under what permit?"
#         place: "pnp"
#         starter: "food-in-the-space"
#       - id: "garden-incidents"
#         title: "Incident reports"
#         asks: "How does someone report something
#           that went wrong in the garden, and to whom?"
#         place: "pnp"
#         starter: "incident-reports"
#       - id: "garden-members-rights"
#         title: "Members’ rights and duties"
#         asks: "What may every member expect of the garden,
#           and what does each one do for it?"
#         place: "bylaws"
#         starter: "members-and-volunteers"
#       - id: "garden-plot-season"
#         title: "A plot each season"
#         asks: "How big is a plot, and by when is each one planted
#           and cleared?"
#         place: "pnp"
#         starter: "a-plot-each-season"
#       - id: "garden-activities"
#         title: "Proposing an activity"
#         asks: "How does a member propose an event or a program,
#           who approves it, and when may it be announced?"
#         place: "pnp"
#         starter: "activity-proposals"
#       - id: "garden-partners"
#         title: "Partners and sponsors"
#         asks: "Who approves a partnership or a sponsor,
#           and what does its proposal have to disclose?"
#         place: "pnp"
#         starter: "partners-and-outside-help"
#       - id: "garden-money"
#         title: "Money in the open"
#         asks: "Who signs for the garden’s account,
#           who looks over the books besides the treasurer,
#           and when do the members hear how the money stands?"
#         place: "pnp"
#         starter: "money-in-the-open"
package handbook.mlt.checklist

import rego.v1

# The checklist, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.checklist
}

local := record.local
