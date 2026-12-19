CREATE VIEW delivery_fact AS
SELECT e.event_id, e.trip_id, e.load_id, e.event_type, e.facility_id, f.facility_name, f.facility_type,
  DATE(e.scheduled_datetime) AS scheduled_date, l.customer_id, l.route_id,
  ROUND(TIMESTAMPDIFF(SECOND, e.scheduled_datetime, e.actual_datetime) / 60, 1) AS delay_min,
  e.detention_minutes,
  CASE WHEN ABS(TIMESTAMPDIFF(SECOND, e.scheduled_datetime, e.actual_datetime)) <= 7200 THEN 1 ELSE 0 END AS is_on_time,
  CASE WHEN TIMESTAMPDIFF(SECOND, e.scheduled_datetime, e.actual_datetime) > 7200 THEN 1 ELSE 0 END AS is_late
FROM delivery_events e JOIN loads l ON l.load_id = e.load_id
LEFT JOIN facilities f ON f.facility_id = e.facility_id;


CREATE VIEW trip_fact AS
SELECT t.trip_id, t.load_id, t.truck_id, t.dispatch_date, l.customer_id,
  l.route_id, l.booking_type, t.actual_distance_miles,
  ROUND(l.revenue + l.fuel_surcharge + l.accessorial_charges, 2) AS total_revenue,
  ROUND(t.fuel_gallons_used * pm.price_per_gallon, 2) AS est_fuel_cost,
  ROUND((l.revenue + l.fuel_surcharge + l.accessorial_charges)
   - (t.fuel_gallons_used * pm.price_per_gallon), 2) AS margin_after_fuel
FROM trips t
JOIN loads l ON l.load_id = t.load_id
LEFT JOIN (
  SELECT DATE_FORMAT(purchase_date, '%Y-%m-01') AS month_start,
         SUM(total_cost) / SUM(gallons) AS price_per_gallon
  FROM fuel_purchases
  GROUP BY DATE_FORMAT(purchase_date, '%Y-%m-01')
) pm ON pm.month_start = DATE_FORMAT(t.dispatch_date, '%Y-%m-01')