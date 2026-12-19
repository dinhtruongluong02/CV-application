SELECT *
FROM delivery_events 
LIMIT 20;
(#This can apply to other tables to check their overview)

#Check null value in important tables
SELECT 'trips' AS tbl, 'driver_id' AS col, COUNT(*) - COUNT(driver_id) AS missing, COUNT(*) AS total FROM trips
UNION ALL SELECT 'trips', 'truck_id', COUNT(*) - COUNT(truck_id), COUNT(*) FROM trips
UNION ALL SELECT 'trips', 'trailer_id', COUNT(*) - COUNT(trailer_id), COUNT(*) FROM trips
UNION ALL SELECT 'loads', 'customer_id', COUNT(*) - COUNT(customer_id), COUNT(*) FROM loads
UNION ALL SELECT 'loads', 'route_id', COUNT(*) - COUNT(route_id), COUNT(*) FROM loads
UNION ALL SELECT 'loads', 'revenue', COUNT(*) - COUNT(revenue), COUNT(*) FROM loads
UNION ALL SELECT 'delivery_events', 'scheduled_datetime', COUNT(*) - COUNT(scheduled_datetime), COUNT(*) FROM delivery_events
UNION ALL SELECT 'delivery_events', 'actual_datetime', COUNT(*) - COUNT(actual_datetime), COUNT(*) FROM delivery_events
UNION ALL SELECT 'delivery_events', 'facility_id', COUNT(*) - COUNT(facility_id), COUNT(*) FROM delivery_events
UNION ALL SELECT 'customers', 'customer_id',   COUNT(*) - COUNT(customer_id), COUNT(*) FROM customers
UNION ALL SELECT 'customers', 'customer_type', COUNT(*) - COUNT(customer_type), COUNT(*) FROM customers
UNION ALL SELECT 'routes', 'route_id', COUNT(*) - COUNT(route_id), COUNT(*) FROM routes
UNION ALL SELECT 'routes', 'origin_city',COUNT(*) - COUNT(origin_city), COUNT(*) FROM routes
UNION ALL SELECT 'routes', 'destination_city',COUNT(*) - COUNT(destination_city), COUNT(*) FROM routes
UNION ALL SELECT 'routes', 'typical_distance_miles', COUNT(*) - COUNT(typical_distance_miles), COUNT(*) FROM routes
UNION ALL SELECT 'facilities', 'facility_id', COUNT(*) - COUNT(facility_id), COUNT(*) FROM facilities;

#Check orphans
SELECT 'loads -> customers' AS relationship, COUNT(*) AS orphans
	FROM loads l LEFT JOIN customers c ON c.customer_id = l.customer_id WHERE c.customer_id IS NULL
UNION ALL
SELECT 'loads -> routes', COUNT(*)
	FROM loads l LEFT JOIN routes r ON r.route_id = l.route_id WHERE r.route_id IS NULL
UNION ALL
SELECT 'trips -> loads', COUNT(*)
	FROM trips t LEFT JOIN loads l ON l.load_id = t.load_id WHERE l.load_id IS NULL
UNION ALL
SELECT 'events -> trips', COUNT(*)
	FROM delivery_events e LEFT JOIN trips t ON t.trip_id = e.trip_id WHERE t.trip_id IS NULL
UNION ALL
SELECT 'events -> facilities', COUNT(*)
	FROM delivery_events e LEFT JOIN facilities f ON f.facility_id = e.facility_id WHERE f.facility_id IS NULL
UNION ALL
SELECT 'fuel -> trips', COUNT(*)
	FROM fuel_purchases p LEFT JOIN trips t ON t.trip_id = p.trip_id WHERE t.trip_id IS NULL;
    
#Percentage of trips with fuel purchase

SELECT ROUND(AVG(fp.trip_id IS NOT NULL)*100, 1) AS pct_fuel_purchase
FROM trips t LEFT JOIN (SELECT DISTINCT trip_id FROM fuel_purchases) fp 
			 ON fp.trip_id = t.trip_id;
   
#Check event numbers and trip per load
SELECT events_per_trip
FROM (SELECT trip_id, COUNT(*) as events_per_trip 
    FROM delivery_events 
    GROUP BY trip_id) trip_event_counts
GROUP BY events_per_trip;

SELECT (COUNT(*)/COUNT(DISTINCT load_id)) as trip_per_load
FROM trips;

     
#Check on time delivery
SELECT 
    on_time_flag,
    COUNT(*) AS total_rows,
    MIN(delay_minutes) AS min_delay_mins,
    MAX(delay_minutes) AS max_delay_mins
FROM (SELECT scheduled_datetime, actual_datetime,
    TIMESTAMPDIFF(MINUTE, scheduled_datetime, actual_datetime) AS delay_minutes,
    on_time_flag
FROM delivery_events) on_time_tbl
GROUP BY on_time_flag;


