# 📊 Logistics KPI Dashboard (SQL + Power BI)
A report project on a trucking company using SQL and three-tire Power BI dashboard: results, process and operational KPIs. 

## Business context
The company has contracts with 200 customers across 58 routes. Management board wants to know:
* How reliable are our deliveries, and where do delays and detention come from?
* Which routes and customers are the most profitable?
* Are company's trucks and fuel costs under control?

## Key insights
## Dashboard overview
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
SWITCH (TRUE(),
    delivery_fact[delay_min] <-120, "Early > 2h",
    delivery_fact[delay_min] <= 120, "On time (±2h)",
    delivery_fact[delay_min] <= 240, "Late 2-4h",
    "Late > 4h")

Distance Band =                       // routes
SWITCH (TRUE(),
    routes[typical_distance_miles] < 500, "Short (<500 mi)",
    routes[typical_distance_miles] <= 1500, "Medium (500-1,500 mi)",
    "Long (>1,500 mi)" )
```
---
