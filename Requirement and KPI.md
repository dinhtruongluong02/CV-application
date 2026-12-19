# Business Requirements and KPI Dictionary: Logistics KPI Dashboard

## Users and needs

| User | Need |
| :--- | :--- |
| **Management** | Revenue, margin and on-time performance |
| **Logistics manager** | Route performance (delays, on-time, which route is worst/best) |
| **Commercial / pricing** | Which routes earn the most and least per mile |

## Requirements

| # | Requirement |
| :--- | :--- |
| R1 | Show the KPIs defined in the KPI dictionary below |
| R2 | Filter by year and customer type; route page filterable by route length |
| R3 | Pickup and delivery performance |
| R4 | Route-level detail table |
| R5 | Numbers reconcile with the source data (revenue total, row counts) |
| R6 | Key findings written on the report |

---

## KPI dictionary

**Result KPI**: monthly management reporting, shows the outcome. **Process KPI**: logistics follow-up, explains the outcome.

| # | KPI | Tier | Better when | 2022-2024 |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Total Revenue | Result | Higher | $298.6M |
| 2 | Margin after Fuel % | Result | Higher | 75.3% |
| 3 | On-Time Delivery % | Result | Higher | 44.6% |
| 4 | On-Time Pickup % | Process | Higher | 66.7% |
| 5 | Revenue per Mile | Process | Higher | $2.45 |
| 6 | Fuel Cost per Mile | Process | Lower | $0.61 |
| 7 | Avg Detention (min) | Process | Lower | 91.5 |
| 8 | Delivery Timing Distribution | Process | More "on time" | 11.0% early, 44.6% on time, 44.4% late |

## KPI definitions

| KPI | Definition | Formula | Source |
| :--- | :--- | :--- | :--- |
| **Total Revenue** | Linehaul revenue + fuel surcharge + accessorial charges |
| **Margin after Fuel %** | Revenue left after estimated fuel cost |
| **On-Time Delivery %** | Deliveries that arrive within 2 hours (early or late) of the scheduled time | on-time delivery events / all delivery events |
| **On-Time Pickup %** | Same as above, for pickups | on-time pickup events / all pickup events |
| **Revenue per Mile** | Revenue per mile driven |
| **Fuel Cost per Mile** | Estimated fuel cost per mile driven |
| **Avg Detention** | Average waiting time at a facility | 
| **Delivery Timing Distribution** | Share of deliveries that are early > 2h, on time, late 2-4h, late > 4h | 

