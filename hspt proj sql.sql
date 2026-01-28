create database hsptl_mngment;
use hsptl_mngment;

CREATE TABLE `appointments` (
  `appointment_id` INT auto_increment PRIMARY KEY,
  patient_id VARCHAR( 4 ),
  doctor_id VARCHAR( 4 ),
  `appointment_date` DATETIME,
  `appointment_time` DATETIME,
  `reason_for_visit` VARCHAR( 12 ),
  `status` VARCHAR( 12 ),
  FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
  FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id));

CREATE TABLE doctors (
    doctor_id varchar(4) PRIMARY KEY,
    first_name VARCHAR(100),last_name VARCHAR(100),
    specialization VARCHAR(100),
    phone_number VARCHAR(15),
    years_experience varchar(4),
    hospital_branch varchar(30),
    email VARCHAR(100));

CREATE TABLE `patients` (
  patient_id VARCHAR( 4 ) PRIMARY KEY,
  first_name VARCHAR(100),last_name VARCHAR(100),
  `gender` VARCHAR( 6 ),date_of_birth datetime,
  contact_number VARCHAR( 12 ),
  `address` VARCHAR( 37 ),insurance_provider VARCHAR( 20 ),
  insurance_number VARCHAR( 20 ),
  `email` VARCHAR( 100 ));

CREATE TABLE treatments (
    treatment_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT,
    treatment_type varchar(20),
    description varchar (50),
    cost DECIMAL(10,2),
    treatment_date date,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id));

CREATE TABLE billing (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id varchar(4),
    treatment_id int,
    bill_date DATE,
    amount DECIMAL(10,2),
    payment_status ENUM('Paid','Failed','Pending'),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (treatment_id) REFERENCES treatments(treatment_id));

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/Users/INDIA/OneDrive/Desktop/Hospital Management Project/patients.csv'
INTO TABLE patients
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(patient_id, first_name, last_name, gender, date_of_birth, contact_number, address, insurance_provider, insurance_number, email);

LOAD DATA LOCAL INFILE 'C:/Users/INDIA/OneDrive/Desktop/Hospital Management Project/appointments.csv'
INTO TABLE appointments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(appointment_id, patient_id, doctor_id, appointment_date, appointment_time, reason_for_visit, status);

LOAD DATA LOCAL INFILE 'C:/Users/INDIA/OneDrive/Desktop/Hospital Management Project/treatments.csv'
INTO TABLE treatments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(treatment_id, appointment_id, treatment_type, description, cost, treatment_date);

select * from patients;
select * from billing;
select * from treatments;
select * from appointments;
select * from doctors;

SELECT COUNT(*) AS total_patients FROM patients;
SELECT 
    CONCAT(first_name, ' ', last_name) AS name,
    TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) AS age
	FROM patients WHERE TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) > 50;
select * from appointments where appointment_date >now();
SELECT doctor_id, COUNT(*) AS total_appointments
   FROM appointments
   GROUP BY doctor_id;
SELECT DISTINCT reason_for_visit FROM appointments;
SELECT * FROM billing WHERE payment_status = 'pending';

SELECT AVG(cost) AS avg_treatment_cost FROM treatments;
SELECT SUM(amount) AS total_revenue FROM billing WHERE payment_status = 'Paid';

-- Find top 5 most frequent treatments
select max(treatment_type) as max_t from treatments; 
select treatment_type, count(*) as t_done from treatments
group by treatment_type;

select treatment_type, count(*) as t_done from treatments
group by treatment_type 
order by t_done desc limit 5; 

 -- Total appointments by specialty
 select d.specialization, count(a.appointment_id) 
   from appointments a join doctors d 
   on a.doctor_id=d.doctor_id
   group by d.specialization;

-- Patients with more than 3 appointments
 select p.patient_id , count(a.appointment_id) as visits 
 from patients p
 join appointments a 
 on p.patient_id=a.patient_id
 group by p.patient_id
 having visits >3;
 
 -- List all doctors who treated more than 5 patients
 select distinct concat(d.first_name, d.last_name) as d_name, count(a.patient_id) as pt
 from appointments a 
 join doctors d on d.doctor_id = a.doctor_id
 group by d_name
 having pt >5;
 
 -- Find monthly billing revenue
 select * from billing;
 select month(bill_date) as month,sum(amount)
 from billing 
 where payment_status = 'paid'
 group by month 
 order by month;       -- or can use date_format(bill_date, '%Y-%m')
 
 -- Find patients who spent the most money
 SELECT patient_id, SUM(amount) AS spent
FROM billing
GROUP BY patient_id
ORDER BY spent DESC;
 
 SELECT concat(p.first_name,p.last_name) as p_name, SUM(b.amount) AS amount_spent
FROM patients p join billing b
on p.patient_id = b.patient_id
GROUP BY p_name
ORDER BY amount_spent DESC
limit 5;       -- wrong grouping since the names are not unique identifiers

 SELECT CONCAT(first_name, last_name), COUNT(*) 
FROM patients
GROUP BY CONCAT(first_name, last_name)
HAVING COUNT(*) > 1;
 
 SELECT concat(p.first_name,p.last_name) as p_name, SUM(b.amount) AS amount_spent
FROM patients p join billing b
on p.patient_id = b.patient_id
GROUP BY p_name,p.patient_id
ORDER BY amount_spent DESC
limit 5;       --  SQL allows you to GROUP BY columns that are NOT in the SELECT clause
 
 -- Order of execution:  join > group by > sum > select
 
 -- Average number of treatments per appointment
 select avg(cnt) as avg_treatmt 
 from
 (select appointment_id, count(*) as cnt from treatments 
 group by appointment_id) as t ;    -- SQL does NOT allow nested aggregate functions directly (in the same SELECT level)

 -- Average number of times each treatment type is used
select avg(cnt) as avg 
from 
(select treatment_type, count(*) as cnt
 from treatments
 group by treatment_type) t;
 
 -- Number of cancelled appointments
 select status, count(*) from appointments 
 where status = 'cancelled'
 group by status;
 
 -- Find doctor revenue contribution
 select concat(d.first_name,d.last_name) as d_name ,sum(t.cost) as revenue from doctors d 
 join appointments a on d.doctor_id = a.doctor_id 
 join treatments t on a.appointment_id = t.appointment_id
 group by d_name,d.doctor_id
 order by revenue desc ;
 
-- Find gender distribution of patients
 select gender,count(*) from patients group by gender;
 
-- Find most common reason for hospital visits
 select reason_for_visit,count(*) as total_visits from appointments
 group by reason_for_visit
 order by total_visits desc limit 1;
 
-- Find doctor with highest average treatment cost
select concat(d.first_name,d.last_name) as d_name, avg(t.cost) as avg_t 
from doctors d
join appointments a on d.doctor_id=a.doctor_id
join treatments t on a.appointment_id=t.appointment_id
group by d_name,d.doctor_id
order by avg_t desc
limit 1;
 
-- Rank doctors by number of appointments 
 select d.doctor_id,concat(d.first_name,d.last_name) as d_name, 
 count(a.appointment_id) as no_of_appoint, 
 rank() over (order by count(a.appointment_id) desc) as rn 
 from doctors d 
 join appointments a on d.doctor_id=a.doctor_id
 group by d.doctor_id,d_name;
 
 -- Find month-over-month growth in revenue
  select date_format(bill_date,'%Y-%m') as month,
  sum(amount) as revenue,
  lag(sum(amount)) over (order by date_format(bill_date,'%Y-%m')) as previous_m,
  round((sum(amount) - lag(sum(amount)) over (order by date_format(bill_date,'%Y-%m')))/
  lag(sum(amount)) over (order by date_format(bill_date,'%Y-%m')) * 100,2) as growth_percent
  from billing 
  group by month;
  
  -- Find patients who haven’t paid any bill yet
  select b.patient_id,concat(p.first_name,p.last_name) as p_name 
  from billing b join patients p on b.patient_id = p.patient_id
  where payment_status ='pending';    -- It finds: Patients who have at least one pending bill
  
  select b.patient_id,concat(p.first_name,p.last_name) as p_name 
  from billing b join patients p on b.patient_id = p.patient_id 
  group by b.patient_id,p_name
  Having sum(case when b.payment_status ='paid' then 1 else 0 end) =0;
  -- Groups all bills per patient >> Counts how many Paid bills >> Keeps only patients with 0 Paid bills
  
  -- Find average time between appointment and billing
  select avg(datediff(b.bill_date,a.appointment_date)) as avg_time
  from billing b join appointments a on b.patient_id=a.patient_id;
  
  -- Find doctors whose patients have highest average spending
  select concat(d.first_name,d.last_name) as d_name, round(avg(b.amount),2) as avg_spend
  from doctors d join appointments a on d.doctor_id=a.doctor_id 
  join billing b on a.patient_id=b.patient_id
  group by d_name
  order by avg_spend desc limit 1;
  
  -- Find top revenue-generating patient per month
  select month,patient_id,tot_amt
  from
  (select sum(amount) as tot_amt,
  month(bill_date) as month,patient_id,
  rank() over (partition by month(bill_date) order by sum(amount) desc) as rnk
  from billing 
  group by month,patient_id) ranked
  where rnk =1;
 
 -- Find doctors who didn’t have any appointments this month
select month(a.appointment_date), concat(d.first_name,d.last_name) as d_name 
from doctors d join appointments a on d.doctor_id=a.doctor_id
where 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 