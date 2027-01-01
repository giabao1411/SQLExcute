-- Lấy ID khách hàng có số lượng order nhiều nhất
select top 1  CustomerID from Orders 
group by CustomerID
order by Count(*) DESC
-- Câu 2 
select * from CITY where COUNTRYCODE = N'USA' and POPULATION > 100000
-- Câu 3 
select CITY, STATE from STATION
-- Câu 4
select distinct CITY from STATION where ID % 2 = 0
-- Câu 5 Tìm số thành phố 
select count(CITY) - count(DISTINCT CITY) from STATION
-- Câu 6: Tìm 2 thành phố có tên ngắn nhất và dài nhất , duy nhất
SELECT TOP 1 CITY, LEN(CITY) 
FROM STATION 
ORDER BY LEN(CITY) ASC, CITY ASC;

SELECT TOP 1 CITY, LEN(CITY) 
FROM STATION 
ORDER BY LEN(CITY) DESC, CITY ASC;
-- Câu 7: Weather Observation Station 6
select DISTINCT CITY from STATION where CITY LIKE '[aeiou]%'
-- Câu 8: Weather Observation Station 7
select DISTINCT CITY from STATION where CITY LIKE '%[aeiou]'
-- Câu 9: Weather Observation Station 8
select DISTINCT CITY from STATION where CITY LIKE '[aeiou]%' and CITY LIKE '%[aeiou]'
-- Câu 10: Weather Observation Station 9
select DISTINCT CITY from STATION where CITY NOT LIKE '[aeiou]%' 
-- Câu 11: Weather Observation Station 10
select distinct CITY from STATION where CITY not LIKE N'%[ueoai]'
-- Câu 12: Weather Observation Station 11
select distinct CITY from STATION where CITY NOT LIKE N'%[ueoai]' or CITY NOT LIKE N'[ueoai]%'
-- Câu 13: Weather Observation Station 12
select distinct CITY from STATION where CITY NOT LIKE '%[ueoai]' and  CITY NOT LIKE '[ueoai]%'
-- Câu 14: Lấy tên HS thi trên 75đ sắp xếp theo tên 3 ký tự cuối nếu trùng thì sắp xếp theo ID giảm dần
select Name from Students where Marks > 75
ORDER BY RIGHT(Name,3) , ID
-- Câu 15
SELECT name
FROM Employee
Order BY name asc
-- Câu 16
select name
from Employee
where salary > 2000 and months < 10
order by employee_id asc
-- Câu 17: Lọc theo điều kiện trả về loại tam giác theo 3 cạnh A B C
SELECT CASE 
    WHEN (A + B <= C) OR (B + C <= A) OR (A + C <= B) THEN 'Not A Triangle'
    WHEN A = B AND B = C THEN 'Equilateral'
    WHEN A = B OR B = C OR A = C THEN 'Isosceles'
    ELSE 'Scalene'
END
FROM TRIANGLES;
-- Câu 18: The PADs
select Name +'('+LEFT(Occupation,1) +')' from OCCUPATIONS 
order by Name
select 'There are a total of '+ CAST(COUNT(Occupation) as VARCHAR)+ ' ' +LOWER(Occupation)+'s.'
from Occupations
group by Occupation
ORDER BY COUNT(Occupation),Occupation
-- Câu 19: Pivot Occupations
WITH RankedOccupations AS (
    SELECT 
        Name, 
        Occupation,
        ROW_NUMBER() OVER (PARTITION BY Occupation ORDER BY Name) AS RowNum
    FROM OCCUPATIONS
)
SELECT 
    MAX(CASE WHEN Occupation = 'Doctor' THEN Name END) AS Doctor,
    MAX(CASE WHEN Occupation = 'Professor' THEN Name END) AS Professor,
    MAX(CASE WHEN Occupation = 'Singer' THEN Name END) AS Singer,
    MAX(CASE WHEN Occupation = 'Actor' THEN Name END) AS Actor
FROM RankedOccupations
GROUP BY RowNum;
-- Câu 20: BST
select CASE 
WHEN P IS null THEN CAST(N as VARCHAR) +' Root' 
WHEN  N  NOT IN (SELECT P from BST where P is not null ) THEN CAST(N as VARCHAR) +' Leaf'
ELSE CAST(N as VARCHAR) + ' Inner' END
from  BST
order by N
-- Câu 21: New Companies
select cpy.company_code, cpy.founder, 
COUNT(DISTINCT(e.lead_manager_code)),
COUNT(DISTINCT(e.senior_manager_code)),
COUNT(DISTINCT(e.manager_code)),
COUNT(DISTINCT(e.employee_code))
from Company as cpy left join Employee as e on cpy.company_code = e.company_code
GROUP BY cpy.company_code, cpy.founder
ORDER BY cpy.company_code asc
-- Câu 22: Revising Aggregations - The Count Function
select COUNT(Name) from CITY where Population > 100000
-- Câu 23: Revising Aggregations - The SUM Function
select SUM(Population) from CITY where District = N'California'
-- Câu 24: The Blunder
select CEILING(AVG(CAST(Salary as DECIMAL ))-AVG(CAST(REPLACE(Salary,'0','')as DECIMAL))) from employees
-- Câu 25: Revising Aggregations - Averages
select avg(population) from city where district = N'California'
-- Câu 26: Average Population
select AVG(population) from city
-- Câu 27: Japan Population
select SUM(population) from city where countrycode = N'JPN'
-- Câu 28: Population Density Difference
select MAX(population) - MIN(population) from city
-- Câu 29: Top Earners
Select MAX(salary * months) ,COUNT(*)
from Employee
where salary * months = (select MAX(salary*months) from Employee)
-- Câu 30: Weather Observation Station 12
select CAST(ROUND(SUM(LAT_N), 2) as DECIMAL(12,2)), CAST(ROUND(SUM(LONG_W), 2) as DECIMAL(12,2)) from station
-- Câu 31: Weather Observation Station 13
SELECT CAST(SUM(LAT_N) as DECIMAL(12,4)) FROM STATION WHERE LAT_N > 38.7880 and LAT_N < 137.2345
-- Câu 32: Weather Observation Station 14
select CAST(MAX(LAT_N) as decimal(12,4)) from station where lat_n < 137.2345
-- Câu 33: Weather Observation Station 15
select CAST(LONG_W as decimal (12,4)) from STATION where LAT_N = (Select MAX(LAT_N) from station where LAT_N < 137.2345)
-- Câu 34 : Weather Observation Station 16
select top 1 CAST(LAT_N as decimal (12,4)) from station where lat_n > 38.7780
order by lat_n asc 
-- Câu 35: Weather Observation Station 17
select top 1 CAST(LONG_W as decimal (12,4))
from station 
where lat_n > 38.7780
ORDER BY lat_n asc
-- Câu 36: Weather Observation Station 18
SELECT CAST( 
ABS(MIN(LAT_N)-MAX(LAT_N)) + ABS(MIN(LONG_W)-MAX(LONG_W))
as DECIMAL(12,4))
from station
-- Câu 37: Weather Observation Station 19
select CAST( 
    SQRT(
        POWER(MAX(LAT_N)-MIN(LAT_N),2) +
        POWER(MAX(LONG_W)-MIN(LONG_W),2)
    )
    as DECIMAL (12,4))
    from Station
-- Câu 38: Weather Observation Station 20
SELECT CONVERT(DECIMAL(18,4),LAT_N)
FROM STATION
ORDER BY LAT_N
OFFSET (SELECT COUNT(*) FROM STATION) / 2 ROWS
FETCH NEXT 1 ROWS ONLY
-- Câu 39: Population Census
select SUM(cty.population) from CITY as cty join country as cnt on cty.CountryCode = cnt.Code where cnt.continent = N'Asia'
-- Câu 40: African Cities
SELECT ct.Name FROM City as ct join Country as cnt on ct.CountryCode = cnt.Code
WHERE cnt.Continent = N'Africa'
-- Câu 41: Average Population of Each Continent
select cnt.Continent , FLOOR(AVG(ct.Population)) FROM
COUNTRY as cnt join City as ct on cnt.code = ct.CountryCode
group by cnt.Continent
-- Câu 42: Draw The Triangle 1 
declare @var int = 20;
while @var > 0
begin 
print(replicate('* ',@var))
set @var = @var - 1
end
-- Câu 43: Draw The Triangle 2
declare @var int = 1
while @var<=20
begin 
print(replicate('* ',@var))
set @var=@var+1
end
-- Câu 43 : Combine Two Tables
SELECT p.firstName, p.lastName,
a.city, a.state
FROM Person p LEFT JOIN Address a 
ON p.personId = a.personId
-- Câu 44 : Find the employee has salary more than manager
select e1.name as Employee
from Employee as e1 join Employee as e2 on e1.managerId = e2.id and e1.salary > e2.salary
-- Câu 45 : Find duplicate email
select email 
from Person
group by email
having count(email)>1 
-- Câu 46: Customers Who Never Order
select cus.name  as Customers from Customers as cus where id not in (select customerId from orders)
-- Câu 47: Delete Duplicate Email keeping only one unique email with the smallest id 
delete p1
from Person as p1 join Person as p2 on p1.email=p2.email and p1.id > p2.id
-- Câu 48 : Rising Temperature
select w2.id 
from Weather as w1 join Weather as w2 on DATEADD(day,1,w1.recordDate)=w2.recordDate 
and w2.temperature > w1.temperature
-- Câu 49: Game Play Analysis I
select player_id , MIN(event_date) as first_login
from Activity 
group by player_id
-- Câu 50: Employee Bonus
select e.name , b.bonus
from employee as e left join bonus as b on e.empId = b.empId  
where b.bonus < 1000 or b.bonus is null
-- Câu 51: Find Customer Referee
select name
from Customer 
where referee_id is null or referee_id !=2 
-- Câu 52: Customer Placing the Largest Number of Orders
select TOP 1 customer_number 
from orders 
group by customer_number
order by COUNT(*) desc
-- Câu 53: Big Countries
select name , population, area 
from World 
where area >= 3000000 or population >= 25000000
-- Câu 54: Classes With at Least 5 Students
select class 
from Courses 
group by class
having count(*) >=5
-- Câu 55: Sales Person
select name 
from SalesPerson
where sales_id NOT IN(select s.sales_id
from salesperson as s join orders as o on s.sales_id = o.sales_id join company as c on o.com_id = c.com_id 
where c.name = N'RED')
-- Câu 56: Triangle Judgement
select x, y ,z ,
CASE WHEN x + y > z and y+z>x and z+x > y then N'Yes' ELSE N'No' end as triangle 
from Triangle
-- Câu 57: Biggest Single Number
with temp as (select  num
from MyNumbers 
group by num 
having COUNT(*)=1
)
select MAX(num) as num from temp
-- Câu 58: Not Boring Movies
select * 
from Cinema 
where id % 2 = 1 and description != N'boring'
order by rating desc
-- Câu 59 : Swap Sex of Employees
update salary set sex = case when sex=N'm' then  N'f' else  N'm' end 
-- Câu 60 : Actors and Directors Who Cooperated At Least Three Times
select actor_id, director_id 
from ActorDIrector
group by actor_id,director_id 
having COUNT(*) >=3
-- Câu 61: Product Sales Analysis I
select d.product_name, s.year,s.price
from Sales s join Product d on s.product_id = d.product_id
-- Câu 62: Project Employees I
select p.project_id ,CAST(AVG(e.experience_years*1.0)as decimal (12,2)) as average_years
from Project p join Employee e on p.employee_id = e.employee_id
group by p.project_id
-- Câu 63: Sales Analysis III
--C1: subquery
select distinct product_id ,product_name 
from (select p.product_id ,p.product_name  from Product p join sales s on p.product_id = s.product_id
where s.sale_date between '2019-01-01' and '2019-03-31'
) as temp where product_id not in (select product_id 
from sales where sale_date > '2019-03-31' or sale_date <'2019-01-01')
--C2: group by and date [min(date);max(date)] bài toán chỉ nằm duy nhất trong khoảng nên sử dụng min,max 
SELECT p.product_id, p.product_name
FROM Product p
JOIN Sales s ON p.product_id = s.product_id
GROUP BY p.product_id, p.product_name
HAVING MIN(s.sale_date) >= '2019-01-01' 
   AND MAX(s.sale_date) <= '2019-03-31';
-- Câu 64: User Activity for the Past 30 Days I
select activity_date as day , COUNT(distinct user_id) as active_users 
from Activity 
where activity_date between dateadd(day,-29,'2019-07-27') and '2019-07-27' and activity_type in  ('open_session', 'end_session', 'scroll_down', 'send_message')
group by activity_date
-- Câu 65: Article Views I
select distinct author_id as id 
from Views 
where author_id = viewer_id
order by id
-- Câu 66:Reformat Department Table
SELECT 
    id,
    Jan AS Jan_Revenue, Feb AS Feb_Revenue, Mar AS Mar_Revenue,
    Apr AS Apr_Revenue, May AS May_Revenue, Jun AS Jun_Revenue,
    Jul AS Jul_Revenue, Aug AS Aug_Revenue, Sep AS Sep_Revenue,
    Oct AS Oct_Revenue, Nov AS Nov_Revenue, Dec AS Dec_Revenue
FROM 
    Department
PIVOT (
    MAX(revenue)
    FOR month IN (
        [Jan], [Feb], [Mar], [Apr], [May], [Jun], 
        [Jul], [Aug], [Sep], [Oct], [Nov], [Dec]
    )
) AS PivotTable;
-- Câu 67: Queries Quality and Percentage
select query_name,
 CAST(AVG(rating*1.0/position*1.0) as decimal(12,2)) as quality,
 CAST(AVG(CASE when rating < 3 then 1.0 else 0.0 end )*100 as decimal (12,2)) as poor_query_percentage
from Queries 
group by query_name
-- Câu 68: Average Selling Price
select p.product_id ,
CAST(COALESCE(SUM(u.units * p.price) * 1.0 / NULLIF(SUM(u.units), 0), 0) 
        as decimal (12,2)) as average_price
from Prices p left join UnitsSold u on p.product_id = u.product_id and u.purchase_date between p.start_date and p.end_date
group by p.product_id
-- Câu 69: Students and Examinations
SELECT 
    s.student_id,
    s.student_name,
    sub.subject_name,
    COUNT(e.student_id) AS attended_exams
FROM 
    Students s
CROSS JOIN 
    Subjects sub
LEFT JOIN 
    Examinations e 
    ON s.student_id = e.student_id 
   AND sub.subject_name = e.subject_name
GROUP BY 
    s.student_id, 
    s.student_name, 
    sub.subject_name
ORDER BY 
    s.student_id, 
    sub.subject_name;
-- Câu 70: List the Products Ordered in a Period
select p.product_name , sum(o.unit) as unit
from Products p join orders o on p.product_id = o.product_id 
where o.order_date >='2020-02-01' and o.order_date <='2020-02-29'
group by o.product_id,p.product_name
having sum(o.unit)>=100
-- Câu 71: Replace Employee ID With The Unique Identifier
select euni.unique_id , e.name 
from Employees as e left join EmployeeUNI as euni
on e.id = euni.id
-- Câu 72: Top Travellers
select u.name , sum(COALESCE (r.distance,0)) as travelled_distance
from Users u left join Rides r 
on u.id = r.user_id 
group by r.user_id,u.name
order by sum(r.distance) desc , u.name
-- Câu 73: Group Sold Products By The Date
select  sell_date , COUNT(product ) as num_sold, string_agg(product,',') as products
from (
    select distinct sell_date, product 
    from activities 

) as temp
group by sell_date
order by sell_date
-- Câu 74:Find Users With Valid E-Mails
SELECT 
    user_id, 
    name, 
    mail
FROM 
    Users
WHERE 
    mail LIKE '[a-zA-Z]%@leetcode.com'
    and mail  COLLATE Latin1_General_CS_AS LIKE '%@leetcode.com'
    AND LEFT(mail, LEN(mail) - 13) NOT LIKE '%[^a-zA-Z0-9_.-]%';
-- Câu 75: Patients With a Condition
select *
from Patients 
where conditions LIKE N'% DIAB1%' or conditions LIKE N'DIAB1%'
-- Câu 76: Customer Who Visited but Did Not Make Any Transactions
select customer_id ,COUNT(*)count_no_trans
from visits 
where visit_id not in (select visit_id
from transactions)
group by customer_id 
-- C2 : 
SELECT 
    v.customer_id, 
    COUNT(v.visit_id) AS count_no_trans
FROM 
    Visits v
LEFT JOIN 
    Transactions t ON v.visit_id = t.visit_id
WHERE 
    t.transaction_id IS NULL
GROUP BY 
    v.customer_id;
-- Câu 77: Bank Account Summary II
select u.name , SUM(t.amount) balance
from Users u join Transactions t 
on u.account = t.account
group by t.account ,u.name
having SUM(t.amount) >10000
-- Câu 78: Percentage of Users Attended a Contest
select contest_id , 
ROUND(COUNT(distinct user_id)*100.0/(SELECT COUNT(*) from Users),2) as percentage
from Register 
group by contest_id 
order by percentage desc, contest_id 
-- Câu 79: Average Time of Process per Machine
SELECT
    s.machine_id,
    ROUND(AVG(e.timestamp - s.timestamp), 3) AS processing_time
FROM Activity s
JOIN Activity e
    ON s.machine_id = e.machine_id
   AND s.process_id = e.process_id
WHERE s.activity_type = 'start'
  AND e.activity_type = 'end'
GROUP BY s.machine_id;
-- Câu 80: Fix Names in a Table
select user_id, UPPER(LEFT(name, 1)) + LOWER(SUBSTRING(name, 2, LEN(name))) as name from Users
order by user_id
-- Câu 81: Invalid Tweets
select tweet_id 
from Tweets 
where LEN(content) > 15
-- Câu 82: Daily Leads and Partners
select date_id , make_name , COUNT(distinct lead_id) unique_leads , COUNT(distinct partner_id) unique_partners
from DailySales 
group by date_id, make_name
-- Câu 83: Find Followers Count
select user_id , count(follower_id) as followers_count
from Followers
group by user_id 
order by user_id
-- Câu 84: The Number of Employees Which Report to Each Employee
with cte as (select reports_to, COUNT(reports_to) reports_count, round(AVG(age*1.0),0) average_age
from employees 
where reports_to is not null
group by reports_to )
select e.employee_id , e.name , cte.reports_count , cte.average_age
from employees as e join cte on e.employee_id = cte.reports_to
order by employee_id
--c2
select m.employee_id , m.name , COUNT(e.reports_to) reports_count ,ROUND(AVG(e.age*1.0),0) average_age
from employees as e join employees as m 
on e.reports_to = m.employee_id
group by e.reports_to, m.employee_id, m.name
order by employee_id
-- Câu 85: Find Total Time Spent by Each Employee
select event_day as day , emp_id , SUM(out_time - in_time) as total_time
from Employees 
group by event_day , emp_id
-- Câu 86: Recyclable and Low Fat Products
select product_id 
from Products 
where low_fats = N'Y' and recyclable = N'Y'
-- Câu 87: Primary Department for Each Employee
--C1: Subquery
select employee_id , department_id 
from Employee
where primary_flag = N'Y' 
or employee_id IN (select employee_id 
from Employee 
group by employee_id
having COUNT(employee_id) =1
)
--C2: Rownumber()
WITH RankedEmployees AS (
    SELECT 
        employee_id, 
        department_id,
        ROW_NUMBER() OVER(
            PARTITION BY employee_id 
            ORDER BY primary_flag DESC
        ) AS rn
    FROM Employee
)
SELECT 
    employee_id, 
    department_id
FROM RankedEmployees
WHERE rn = 1;
-- Câu 88 : Rearrange Products Table
SELECT product_id, store, price
FROM Products
UNPIVOT (
    price FOR store IN (store1, store2, store3)
) AS UnpivotedTable;
-- Câu 89: Calculate Special Bonus
select employee_id ,
CASE WHEN employee_id % 2 = 1 and LEFT(name,1) != N'M' THEN salary ELSE 0 end as bonus
from employees
order by employee_id
-- Câu 90: The Latest Login in 2020
select user_id , MAX(time_stamp) last_stamp
from Logins 
where time_stamp >='2020-01-01 00:00:00' and time_stamp <='2020-12-31 23:59:59'
group by user_id 
-- Câu 91 :Employees With Missing Information
select COALESCE(e.employee_id, s.employee_id) AS employee_id
from Employees e full outer join salaries s on e.employee_id = s.employee_id
where e.name is null or s.salary is null
order by employee_id
-- Câu 92 : Employees Whose Manager Left the Company
select e.employee_id 
from Employees e left join employees m on e.manager_id = m.employee_id 
where m.employee_id is null and e.salary < 30000 and e.manager_id is not null
order by e.employee_id
-- Câu 93 : Number of Unique Subjects Taught by Each Teacher
select teacher_id , count(distinct subject_id) cnt
from Teacher 
group by teacher_id
-- Câu 94 : Find Valid Emails
select user_id , email
from Users
where email LIKE '%@%.com'                          
  AND email NOT LIKE '%@%@%'                       
  AND email LIKE '[a-zA-Z0-9_]%@[a-zA-Z]%.com'      
  AND email NOT LIKE '%[^a-zA-Z0-9_]%@%.com'        
  AND email NOT LIKE '%@%[^a-zA-Z]%.com'
order by user_id
-- Câu 95 : Find Products with Valid Serial Numbers
SELECT *
FROM Products
WHERE PATINDEX(
'%[^A-Za-z0-9]SN[0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9][^A-Za-z0-9]%',
' ' + description + ' ' COLLATE Latin1_General_CS_AS
) > 0
order by product_id
-- Câu 96 : Find Books with No Available Copies
--c1
with cte as (select book_id, count(book_id) as total
from borrowing_records
where return_date is null
group by book_id)
select lb.book_id , lb.title , lb.author, lb.genre, lb.publication_year, total as current_borrowers
from library_books as lb join cte as c on lb.book_id = c.book_id 
where lb.total_copies = c.total
order by  total desc,lb.title asc
--c2
select lb.book_id, lb.title, lb.author, lb.genre ,lb.publication_year , COUNT(br.book_id) as current_borrowers
from library_books as lb left join borrowing_records as br on lb.book_id = br.book_id
where br.return_date is null
group by lb.book_id , lb.title,lb.author, lb.genre, lb.publication_year, lb.total_copies
having COUNT(br.book_id) = lb.total_copies
order by COUNT(br.book_id) desc , lb.title asc
-- Câu 97: Find Users with High Token Usage
select user_id, COUNT(prompt) as prompt_count ,ROUND(AVG(tokens*1.0),2) as avg_tokens
from prompts 
group by user_id 
having COUNT(prompt) >= 3 and MAX(tokens) > AVG(tokens*1.0)
order by avg_tokens desc , user_id
-- Câu 98: Histogram of Tweets
with cte as (SELECT user_id ,COUNT(user_id) count FROM tweets
where YEAR(tweet_date) = 2022
group by user_id)

select count as tweet_bucket, COUNT(user_id) as user_num from cte 
group by count
-- Câu 99: Data Science Skills
with cte as (SELECT candidate_id,SUM(CASE WHEN skill in ('Python','Tableau','PostgreSQL') then 1 else 0 end) as count FROM candidates
GROUP by candidate_id 
having SUM(CASE WHEN skill in ('Python','Tableau','PostgreSQL') then 1 else 0 end) >2)

select candidate_id from cte 
order by candidate_id;
-- Câu 100 : Page With No Likes
SELECT page_id FROM pages
where page_id not in (select page_id from page_likes WHERE page_id IS NOT NULL)
-- Câu 101 : Unfinished Parts
SELECT part, assembly_step FROM parts_assembly
where finish_date is null
-- Câu 102: Laptop vs Mobile Viewership
select 
 SUM( CASE when device_type='laptop' then 1 else 0 end) as laptop_views,
SUM( Case when device_type in ('tablet','phone') then 1 else 0 end ) as mobile_views
from viewership
-- Câu 103: Average Post Hiatus
SELECT user_id,DATEDIFF(MAX(post_date),MIN(post_date)) as days_between FROM posts
where year(post_date)=2021
group by user_id
having count(post_id) > 1
-- Câu 104: Teams Power Users
select sender_id , COUNT(message_id) as message_count
from messages
where sent_date BETWEEN '2022-08-01 00:00:00' and '2022-08-31 23:59:59'
group by sender_id 
order by message_count desc
LIMIT 2
-- Câu 105: Duplicate Job Listings
with cte as (SELECT company_id , title,description, COUNT(job_id) as count
FROM job_listings
group by company_id , title,description
having COUNT(job_id)>1)
select COUNT(distinct company_id ) as duplicate_companies from cte
-- Câu 106: Cities With Completed Trades
SELECT 
  users.city, 
  COUNT(trades.order_id) AS total_orders 
FROM trades 
INNER JOIN users 
  ON trades.user_id = users.user_id 
WHERE trades.status = 'Completed' 
GROUP BY users.city 
ORDER BY total_orders DESC
LIMIT 3;
-- Câu 107: Average Review Ratings
SELECT EXTRACT(MONTH FROM submit_date) as mth,product_id as product, ROUND(avg(stars),2) as avg_stars FROM reviews
GROUP by product_id , EXTRACT(MONTH FROM submit_date)
order by mth,product
-- Câu 108: Final Account Balance
SELECT account_id ,
SUM(CASE WHEN transaction_type ='Deposit' then amount else -amount end) as final_balance
FROM transactions
GROUP BY account_id
-- Câu 109: App Click-through Rate (CTR)
SELECT app_id ,
ROUND(SUM(CASE WHEN event_type = 'click' then 1 else 0 end)*100.0/SUM(CASE WHEN event_type = 'impression' then 1 else 0 end),2) 
as ctr
FROM events
where EXTRACT(YEAR FROM timestamp) =2022
group by app_id
--Câu 110: Second Day Confirmation
SELECT distinct  e.user_id FROM emails e join texts t 
on e.email_id = t.email_id 
where DATEDIFF(t.action_date,e.signup_date) =1 and t.signup_action = 'Confirmed'
--Câu 111: IBM db2 Product Analytics
with cte as (SELECT e.employee_id , COUNT(distinct q.query_id) FROM  employees e left join queries q 
on e.employee_id = q.employee_id and q.query_starttime BETWEEN '2023-07-01 00:00:00' and '2023-09-30 23:59:59'
group by e.employee_id)
select count as unique_queries  ,
COUNT(employee_id)as employee_count 
from cte 
group by count
order by count
--Câu 112: Cards Issued Difference
SELECT card_name, MAX(issued_amount) - MIN(issued_amount) as difference FROM monthly_cards_issued
group by card_name
order by difference desc
--Câu 113: Compressed Mean
SELECT CAST(SUM(order_occurrences*item_count)/SUM(order_occurrences) as decimal (12,1)) as mean FROM items_per_order
--Câu 114: Pharmacy Analytics (Part 1)
SELECT drug , total_sales - cogs  as total_profit FROM pharmacy_sales
order by total_profit desc
limit 3
--Câu 115: 
with cte as (SELECT manufacturer, total_sales - cogs  as loss
FROM pharmacy_sales
where total_sales - cogs < 0)
select manufacturer,COUNT(manufacturer) as drug_count , SUM(ABS(loss)) as total_loss 
from cte 
group by manufacturer
order by total_loss desc
--C2 :
SELECT 
  manufacturer,
  COUNT(drug) AS drug_count,
  SUM(cogs - total_sales) AS total_loss
FROM pharmacy_sales
WHERE total_sales < cogs
GROUP BY manufacturer
ORDER BY total_loss DESC;
--Câu 116: Pharmacy Analytics (Part 3)
SELECT manufacturer, CONCAT('$', ROUND(SUM(total_sales) / 1000000.0, 0), ' million') as sales_mil  FROM pharmacy_sales
group by manufacturer
order by SUM(total_sales) desc, manufacturer asc;
--Câu 117: Patient Support Analysis (Part 1)
select COUNT(*) from (SELECT policy_holder_id FROM callers
group by policy_holder_id 
having COUNT(case_id) > 2) as cte
--Câu 118:
select
  first_name,last_name,gender
from patients
where gender ='M'
--Câu 119:
select
  first_name,last_name
from patients
where allergies is null
--Câu 120:
select
  first_name
from patients
where first_name LIKE 'C%'
--Câu 121:
select
  first_name,last_name
from patients
where weight between 100 and 120
--Câu 122:
update patients
set allergies = 'NKA'
where allergies is null
--Câu 123:
select
  concat(first_name, ' ', last_name) as full_name
from patients
--Câu 124: 
select distinct p.post_id, p.poster,p.post_text,p.post_keywords,p.post_date from facebook_reactions r join facebook_posts p on r.post_id = p.post_id
where r.reaction = 'heart'
--Câu 125: Finding Updated Records
WITH ranked_salary AS (
    SELECT
        id,
        first_name,
        last_name,
        department_id,
        salary,
        ROW_NUMBER() OVER (
            PARTITION BY id
            ORDER BY salary DESC
        ) AS rn
    FROM ms_employee_salary
)
SELECT
    id,
    first_name,
    last_name,
    department_id,
    salary
FROM ranked_salary
WHERE rn = 1
ORDER BY id ASC
--Câu 125:  Total Cost Of Orders
select c.id, c.first_name , SUM(o.total_order_cost) as sum  from customers c join orders o on
c.id = o.cust_id
group by c.id , c.first_name 
order by c.first_name
--Câu 126: Workers With The Highest Salaries
select distinct t.worker_title as best_paid_title
from worker w join title t on w.worker_id = t.worker_ref_id
where w.salary = (select MAX(w1.salary) from worker w1 join title t1 
on w1.worker_id = t1.worker_ref_id)
order by best_paid_title
--Câu 127: Average Salaries
SELECT
    department,
    first_name,
    salary,
    AVG(salary) OVER (PARTITION BY department ORDER BY department) AS avg_salary
FROM employee;
--Câu 128: Calculate Samantha's and Lisa's total sales revenue
select SUM(sales_revenue) from sales_performance
where salesperson in ('Samantha','Lisa');
--Câu 129: Wine varieties tasted by 'Roger Voss'
 distinct variety  from winemag_p2
where taster_name ='Roger Voss' and region_1 is not null
--Câu 130: Hour Of Highest Gas Expense
select hour from lyft_rides
where gasoline_cost = (select MAX(gasoline_cost) from lyft_rides)
--Câu 131: Find all Lyft rides which happened on rainy days before noon
select * from lyft_rides
where weather = 'rainy' and hour < 12
--Câu 132: Lyft Driver Wages
select * from lyft_drivers
where yearly_salary <= 30000 or yearly_salary >=70000
--Câu 133: Artist Appearance Count
select artist, COUNT(id) as n_occurences
from spotify_worldwide_daily_song_ranking
group by artist
order by n_occurences 
--Câu 134: Top Ranked Songs
select trackname, COUNT(*) as streaming  from spotify_worldwide_daily_song_ranking
where position = 1
group by trackname
order by streaming 
--Câu 135: Olympics Events List By Age
select MIN(age) lowest_age ,
        AVG(age) mean_age,
        MAX(age) highest_age
from olympics_athletes_events;
--Câu 136: Order Details
select c.first_name, o.order_date ,o.order_details, o.total_order_cost from customers c join orders o on c.id = o.cust_id
where c.first_name in ('Jill','Eva')
order by c.id asc
--Câu 137: Departments With 5 Employees
select department from employee
group by department
having COUNT(id)>=5
--Câu 138: Titanic Survivors and Non-Survivors
select survived,
        SUM(CASE WHEN pclass = 1 then 1 else 0 end) as first_class,
        SUM(CASE WHEN pclass = 2 then 1 else 0 end) as second_class,
        SUM(CASE WHEN pclass = 3 then 1 else 0 end) as third_class
        from titanic
        group by survived
--Câu 139: April Admin Employees
select COUNT(*) as n_admins from worker
where department = 'Admin' and EXTRACT(MONTH FROM joining_date) >= 4
--Câu 140: First Names With Six Letters Ending in 'h'
select * from worker
where LENGTH(first_name) = 6 and first_name LIKE '%h'
--Câu 141: Find drafts which contains the word 'optimism'
select * from google_file_store
where LOWER(filename) LIKE 'draft%' and LOWER(contents) LIKE '%optimism%'
--Câu 142: Number of violations
select extract (year from inspection_date) as year , COUNT(violation_id) as n_violations from sf_restaurant_health_violations
where business_name ='Roxanne Cafe' and violation_id is not null 
group by extract (year from inspection_date)
--Câu 143: Inspection For Glassell Coffee Shop
select * from los_angeles_restaurant_health_inspections
where owner_name ='GLASSELL COFFEE SHOP LLC'
--Câu 144: Churro Activity Date
select activity_date, pe_description from los_angeles_restaurant_health_inspections
where facility_name = 'STREET CHURROS'
--Câu 145: Most Profitable Financial Company
select company , continent from forbes_global_2010_2014
where sector = 'Financials' and profits = (select MAX(profits) from forbes_global_2010_2014
where sector='Financials')
--Câu 146: MacBookPro User Event Count
select event_name , COUNT(*) as event_count from playbook_events
where device = 'macbook pro'
group by event_name
--Câu 147: High Earners in Support Departments
select first_name , last_name,department, salary from techcorp_workforce
where salary > 80000 and department in ('HR','Admin')
--Câu 148: Unique Users Per Client Per Month
select client_id,EXTRACT(MONTH from time_id) as month , COUNT(DISTINCT user_id) from fact_events
group by client_id, EXTRACT (MONTH  from time_id)
--Câu 149: Products Report Summary
SELECT
    p.product_category,
    COUNT(DISTINCT t.transaction_id) AS unique_transactions,
    SUM(t.sales) AS total_sales
FROM wfm_transactions AS t
JOIN wfm_products AS p
    ON t.product_id = p.product_id
WHERE t.transaction_date >= '2017-01-01'
  AND t.transaction_date < '2018-01-01'
GROUP BY p.product_category
ORDER BY total_sales DESC;
--Câu 150: Employees' Without Annual Review
select * from uber_employees e
where NOT EXISTS (select 1
from uber_annual_review r 
where r.emp_id = e.id)
--Câu 151: Total Order Per Status Per Service
select service_name, 
status_of_order,
SUM(monetary_value) as total_order
from uber_orders
group by service_name , status_of_order
--Câu 152: Monthly Active Users
select account_id , COUNT(DISTINCT user_id) as user  from sf_events
where record_date >='2021-01-01' and record_date <'2021-02-01'
group by account_id 
--Câu 153: User Growth Rate
with monthly_mau as (select account_id ,
COUNT(DISTINCT CASE WHEN record_date >= '2020-12-01' and record_date <'2021-01-01' then user_id end) as total_user_dec,
COUNT(DISTINCT CASE WHEN record_date >='2021-01-01' and record_date <'2021-02-01' then user_id end)
as total_user_jan
from sf_events
where record_date >= '2020-12-01' and record_date <'2021-02-01'
group by account_id)
select account_id ,
(total_user_jan-total_user_dec )*1.0/NULLIF(total_user_dec,0) as growth_rate
from monthly_mau
--Câu 154: Abigail Breslin Nominations
select COUNT(distinct movie)  from oscar_nominees
where nominee = 'Abigail Breslin'
--Câu 155: Salaries Differences
SELECT 
    ABS(
        COALESCE(MAX(CASE WHEN d.department = 'marketing' THEN e.salary END),0) - 
        COALESCE(MAX(CASE WHEN d.department = 'engineering' THEN e.salary END),0)
    ) AS salary_difference
FROM db_employee e
JOIN db_dept d 
    ON e.department_id = d.id
WHERE d.department IN ('marketing', 'engineering')
--Câu 156: Mobile Share Events by App
select app , COUNT(*) as count_share from app_events
where platform = 'Mobile'
and event_type ='share'
group by app
--Câu 156: Number of Comments Per User in 30 days before 2020-02-10
select user_id,
    SUM(number_of_comments) AS total_comments 
    from fb_comments_count
where created_at between ('2020-02-10'::date - interval '30 days') and '2020-02-10'
group by user_id 
having sum(number_of_comments) >0
--Câu 157: Captain Base Pay
select employeename, basepay from sf_public_salaries
WHERE jobtitle ILIKE '%police%'
  AND jobtitle ILIKE '%captain%'
--Câu 158: Submission Types
select user_id from loans
where type in ('Refinance','InSchool')
--Câu 159: Bikes Last Used
select bike_number, MAX(end_time) as last_used
from dc_bikeshare_q1_2012
group by bike_number
order by last_used desc
--Câu 160: Email Preference Missing
select * from library_usage
where circulation_active_year = 2016 and notice_preference_definition = 'email' and provided_email_address = false
--Câu 161: Customer Details
select first_name,last_name,city,order_details from customers c left join orders o on c.id = o.cust_id