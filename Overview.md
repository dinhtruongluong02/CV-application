# 📊 Logistics KPI Dashboard (SQL + Power BI)
A report project on a trucking company using SQL and three-tire Power BI dashboard: results, process and operational KPIs. 

Dashboard: https://app.powerbi.com/links/x1VTt_KwjF?ctid=1dd71fe7-08b2-4aeb-aa8f-b276a64f6884&pbi_source=linkShare&bookmarkGuid=7e8bc425-71ff-4f90-b140-15a4f0ee67ba

## Business context
The company has contracts with 200 customers across 58 routes. Management board wants to know:
* How reliable are our deliveries, and where do delays and detention come from?
* Which routes and customers are the most profitable?
* Are company's trucks and fuel costs under control?

## Data
12 CSV files on trips, loads, delivery events, fuel purchases, trucks and customers. 

7 tables are used: 
| Table | Content & Key Fields |
| :--- | :--- |
| **loads** | Shipment details, revenue, booking type |
| **trips** | Actual trip performance, fuel consumption, duration |
| **delivery_events** | Pickup/delivery timestamps, detention, on-time status |
| **routes** | Origin-destination pairs, distances, rate structures |
| **facilities** | Terminal and warehouse locations, capacity |
| **customers** | Customer accounts, contract types, revenue potential |
| **fuel_purchases** | Fuel transactions, prices, locations |

---

## Data Preparation and Quality
### Preparation in SQL
* Built two fact views, each with one clear grain:
  * **vw_trip_fact**: one row per trip, with total revenue, estimated fuel cost and margin after fuel.
  * **vw_delivery_fact**: one row per pickup or delivery event, with delay in minutes and on-time / late flags
* The two views are kept separate on purpose: every trip has exactly two events, so joining them and summing revenue would double it.
* There are 0 duplication keys and 0 orphan records among tables used to make fact tables (loads, trips and delivery_events).
* On-time flag falls under +/- 2 hour window (only 11 of 170,820 rows differ, due to rounding to seconds).
### Data model in PowerBI
* Star schema with two fact tables (`trip_fact`, `delivery_fact`) and shared dimensions (`Date`, `routes`, `customers`, `facilities`). All relationships are one-to-many from dimension to fact, single filter direction. The two fact tables are not linked directly; they meet through the shared dimensions. Measures are kept in a separate _Measures table.

<img width="868" height="455" alt="Scherm­afbeelding 2026-12-19 om 13 34 50" src="https://github.com/user-attachments/assets/9fa6174c-bce2-4f0a-9bdb-80455a757db0" />

---

## Key DAX Calculations

```dax
// Revenue and cost (trip_fact)
Total Revenue = SUM (trip_fact[total_revenue])

Revenue per Mile = DIVIDE ([Total Revenue], SUM ( trip_fact[actual_distance_miles]))

Fuel Cost per Mile =
DIVIDE(SUM( trip_fact[est_fuel_cost]), SUM (trip_fact[actual_distance_miles]))

// ratio of totals, not an average of trip-level percentages
Margin after Fuel pct =
DIVIDE (SUM(trip_fact[margin_after_fuel]), [Total Revenue])

// Service (delivery_fact)
On-Time Delivery =
CALCULATE (AVERAGE(delivery_fact[is_on_time]), delivery_fact[event_type] = "Delivery")

On-Time Pickup =
CALCULATE (AVERAGE(delivery_fact[is_on_time]), delivery_fact[event_type] = "Pickup")

// Calculated columns
Delay Bucket =                        // delivery_fact
SWITCH(TRUE(),
    delivery_fact[delay_min] <-120, "Early > 2h",
    delivery_fact[delay_min] <= 120, "On time (±2h)",
    delivery_fact[delay_min] <= 240, "Late 2-4h",
    "Late > 4h")

Distance Band =                       // routes
SWITCH(TRUE(),
    routes[typical_distance_miles] < 500, "Short (<500 mi)",
    routes[typical_distance_miles] <= 1500, "Medium (500-1,500 mi)",
    "Long (>1,500 mi)")
```
---

## Data Visualization

<img width="1240" height="715" alt="Scherm­afbeelding 2026-12-19 om 13 36 32" src="https://github.com/user-attachments/assets/05269dd2-a660-4651-b6a9-b805d83d7f43" />

<img width="1244" height="699" alt="Scherm­afbeelding 2026-12-19 om 13 36 12" src="https://github.com/user-attachments/assets/c856a128-6da3-4990-8ebc-7fb6fd599b1f" />

---
## Key Insights

### 1. Service performance
* Delivery is the weak link. Only 44.6% of deliveries arrive within 2 hours of the scheduled time, compared with 66.7% for pickups, and neither has improved over the three years.
* The problem is lateness, not early arrival. 44% of deliveries arrive more than 2 hours late, and about half of those are more than 4 hours late. Only 11% arrive too early.
* Detention at delivery averages 107 minutes, about 30 minutes longer than at pickup.
### 2. Financial performance
* Revenue is flat: about $99-100M per year (around $8.3M per month) and revenue per mile stays at about $2.44.
* Margin after fuel rose from 73.3% to 76.9%, driven entirely by cost: fuel cost per mile fell 13% ($0.65 to $0.57), not by better pricing.
### 3. Route profitability
* Price per mile decides route margin. Fuel cost per mile is almost identical on every route ($0.60-0.61), so margin moves one-to-one with price per mile.
* Revenue per mile ranges from $1.70 (Charlotte - Denver) to $3.62 (Philadelphia - New York).
* Short routes earn the most per mile but barely matter for revenue: routes under 500 miles earn $2.73 per mile but bring only 1.6% of revenue. Long routes (over 1,500 miles) bring 67% of revenue at $2.43 per mile.

## Recommendations
* Make delivery punctuality the main operational KPI. Investigate the delivery leg first (transit time assumptions, appointment slots, detention at receiving facilities), since pickup performance is much better.
* Do not rely on fuel prices to protect margin. The margin improvement came from cheaper fuel and can reverse; review price per mile on the lowest-priced long routes, where most revenue is earned.
* Review rates on the bottom routes in the route table (for example Charlotte - Denver at $1.70 per mile) against the network average of $2.45.

