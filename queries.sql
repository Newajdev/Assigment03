create table role(
  id serial primary key,
  role_name varchar(30) unique not null 
)

create table vehicalType(
  id serial primary key,
    type_name varchar(50) unique not null
)


create table availabilityStatus(
  id serial primary key,
    status_name varchar(50) unique not null
)


create table rentalStatus(
  id serial primary key,
    status_name varchar(50) unique not null
)

  create table users(
  u_id serial primary key,
  user_name varchar(200) not null,
  email varchar(100) unique not null,
  phone varchar(14) unique not null,
  password varchar(255) not null,
  role int references role(id) on delete cascade,
  created_at timestamp default now(),
  updated_at timestamp default now()
  )

  create table vehicles(
  v_id serial primary key,
  vehicle_name varchar(500) not null,
  vehicle_type int not null references vehicaltype(id) on delete cascade,
  registration_number varchar(20) unique not null,
  daily_rent_price decimal(10,2) not null,
  availability int not null references availabilitystatus(id) on delete cascade,
  vehical_add_at timestamp default now()
  )


create table bookings (
    b_id serial primary key,
    customer_id int not null references users(u_id) on delete cascade,
    vehicle_id int not null references vehicles(v_id) on delete cascade,
    rent_start_date date not null,
    rent_end_date date not null,
    total_price decimal(10,2) not null,
    status INT not null references rentalStatus(id) on delete cascade
)

INSERT INTO role (role_name) VALUES
('Admin'),
('Customer');

INSERT INTO VehicalType (type_name) VALUES
('car'),
('bike'),
('truck');

INSERT INTO availabilitystatus (status_name) VALUES
('available'),
('rented'),
('maintenance');

INSERT INTO rentalStatus (status_name) VALUES
('pending'),
('confirmed'),
('completed');

INSERT INTO users (user_name, email, phone, password, role)
VALUES
('Alice', 'alice@example.com', '1234567890', 'hashed_pass', 2),
('Bob', 'bob@example.com', '0987654321', 'hashed_pass', 1),
('Charlie', 'charlie@example.com', '1122334455', 'hashed_pass', 2);

INSERT INTO vehicles 
(vehicle_name, vehicle_type, registration_number, daily_rent_price, availability)
VALUES
('Toyota Corolla', 1, 'ABC-123', 50, 1),
('Honda Civic', 1, 'DEF-456', 60, 2),
('Yamaha R15', 2, 'GHI-789', 30, 1),
('Ford F-150', 3, 'JKL-012', 100, 3);

INSERT INTO bookings 
(customer_id, vehicle_id, rent_start_date, rent_end_date, total_price, status)
VALUES
(1, 2, '2023-10-01', '2023-10-05', 240, 3),
(1, 2, '2023-11-01', '2023-11-03', 120, 3),
(3, 2, '2023-12-01', '2023-12-02', 60, 2),
(1, 1, '2023-12-10', '2023-12-12', 100, 1);





select 
    b.b_id as booking_id,
    u.user_name as customer_name,
    v.vehicle_name,
    b.rent_start_date as start_date,
    b.rent_end_date as end_date,
    rs.status_name as status
from bookings b
inner join users u 
    on b.customer_id = u.u_id
inner join vehicles v 
    on b.vehicle_id = v.v_id
inner join rentalStatus rs
    on b.status = rs.id
order by b.b_id;


select 
    v.v_id as vehicle_id,
    v.vehicle_name as name,
    vt.type_name as type,
    v.registration_number,
    v.daily_rent_price as rental_price,
    ast.status_name as status
from vehicles v
inner join VehicalType vt 
    on v.vehicle_type = vt.id
inner join availabilitystatus ast
    on v.availability = ast.id
WHERE NOT EXISTS (
    select 1
    from bookings b
    WHERE b.vehicle_id = v.v_id
);


select 
    v.v_id as vehicle_id,
    v.vehicle_name as name,
    vt.type_name as type,
    v.registration_number,
    v.daily_rent_price as rental_price,
    ast.status_name as status
from vehicles v
inner join VehicalType vt 
    on v.vehicle_type = vt.id
inner join availabilitystatus ast
    on v.availability = ast.id
where 
    vt.type_name = 'car'
    and ast.status_name = 'available';


select 
    v.vehicle_name,
    count(b.b_id) as total_bookings
from bookings b
inner join vehicles v
    on b.vehicle_id = v.v_id
group by v.vehicle_name
having count(b.b_id) > 2;









