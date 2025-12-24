# Vehicle Rental Database Management System 

### Core Tables

#### 1. **role**
Stores user role types (Admin, Customer)
- `id` (Primary Key)
- `role_name` (Unique)

#### 2. **vehicalType**
Defines vehicle categories
- `id` (Primary Key)
- `type_name` (Unique) - e.g., car, bike, truck

#### 3. **availabilityStatus**
Tracks vehicle availability states
- `id` (Primary Key)
- `status_name` (Unique) - e.g., available, rented, maintenance

#### 4. **rentalStatus**
Manages booking status
- `id` (Primary Key)
- `status_name` (Unique) - e.g., pending, confirmed, completed

#### 5. **users**
Stores customer and admin information
- `u_id` (Primary Key)
- `user_name`
- `email` (Unique)
- `phone` (Unique)
- `password`
- `role` (Foreign Key → role.id)
- `created_at`, `updated_at` (Timestamps)

#### 6. **vehicles**
Contains vehicle inventory details
- `v_id` (Primary Key)
- `vehicle_name`
- `vehicle_type` (Foreign Key → vehicalType.id)
- `registration_number` (Unique)
- `daily_rent_price`
- `availability` (Foreign Key → availabilityStatus.id)
- `vehical_add_at` (Timestamp)

#### 7. **bookings**
Records all rental transactions
- `b_id` (Primary Key)
- `customer_id` (Foreign Key → users.u_id)
- `vehicle_id` (Foreign Key → vehicles.v_id)
- `rent_start_date`
- `rent_end_date`
- `total_price`
- `status` (Foreign Key → rentalStatus.id)


## SQL Queries and Solutions

### Query 1: Retrieve All Bookings with Customer and Vehicle Details

```sql
SELECT 
    b.b_id AS booking_id,
    u.user_name AS customer_name,
    v.vehicle_name,
    b.rent_start_date AS start_date,
    b.rent_end_date AS end_date,
    rs.status_name AS status
FROM bookings b
INNER JOIN users u 
    ON b.customer_id = u.u_id
INNER JOIN vehicles v 
    ON b.vehicle_id = v.v_id
INNER JOIN rentalStatus rs
    ON b.status = rs.id
ORDER BY b.b_id;
```

**Solution Explanation:**
- Uses **INNER JOIN** to combine data from four tables
- Joins `bookings` with `users` to get customer names
- Joins `bookings` with `vehicles` to get vehicle information
- Joins `bookings` with `rentalStatus` to get human-readable status
- Orders results by booking ID for easy reference


### Query 2: Find Vehicles That Have Never Been Booked

```sql
SELECT 
    v.v_id AS vehicle_id,
    v.vehicle_name AS name,
    vt.type_name AS type,
    v.registration_number,
    v.daily_rent_price AS rental_price,
    ast.status_name AS status
FROM vehicles v
INNER JOIN VehicalType vt 
    ON v.vehicle_type = vt.id
INNER JOIN availabilitystatus ast
    ON v.availability = ast.id
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.vehicle_id = v.v_id
);
```

**Solution Explanation:**
- Uses **NOT EXISTS** subquery to filter vehicles without bookings
- The subquery checks if any booking record exists for each vehicle
- Returns only vehicles where no matching booking is found
- Includes vehicle type and availability status for context


### Query 3: List Available Cars

```sql
SELECT 
    v.v_id AS vehicle_id,
    v.vehicle_name AS name,
    vt.type_name AS type,
    v.registration_number,
    v.daily_rent_price AS rental_price,
    ast.status_name AS status
FROM vehicles v
INNER JOIN VehicalType vt 
    ON v.vehicle_type = vt.id
INNER JOIN availabilitystatus ast
    ON v.availability = ast.id
WHERE 
    vt.type_name = 'car'
    AND ast.status_name = 'available';
```

**Solution Explanation:**
- Filters vehicles by two conditions using **WHERE** clause
- First condition: `vt.type_name = 'car'` - only car type vehicles
- Second condition: `ast.status_name = 'available'` - only available vehicles
- Uses **AND** operator to ensure both conditions are met
- Useful for customers searching for available cars to rent



### Query 4: Find Popular Vehicles (Booked More Than 2 Times)
```sql
SELECT 
    v.vehicle_name,
    COUNT(b.b_id) AS total_bookings
FROM bookings b
INNER JOIN vehicles v
    ON b.vehicle_id = v.v_id
GROUP BY v.vehicle_name
HAVING COUNT(b.b_id) > 2;
```

**Solution Explanation:**
- Uses **GROUP BY** to aggregate bookings by vehicle
- **COUNT()** function calculates total bookings per vehicle
- **HAVING** clause filters groups after aggregation (not WHERE)
- Only shows vehicles with more than 2 bookings
- Helps identify high-demand vehicles for business insights

