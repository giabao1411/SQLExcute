-- Câu 1: Interviews
-- Tính tổng của từng bảng submission, view .group challenge_id
-- Join 2 bảng tạm đó với bảng challenges left join vì sẽ có trường hợp chỉ có người dùng xem mà không nộp bài và ngược lại 
-- nên lấy hết bên challenges mới đảm bảo đủ dữ liệu
-- group theo contest , hacker_id, name 

with Agg_Submission as (    
    select challenge_id,
    SUM(total_submissions) as sum_total_submission,
    SUM(total_accepted_submissions) as sum_total_accept_submission
    from Submission_Stats 
    GROUP BY challenge_id
),
Agg_Stats as (
    SELECT
    challenge_id,
    SUM(total_views) as sum_total_views,
    SUM(total_unique_views) as sum_total_unique_views
    from View_Stats
    group by challenge_id
    
)
select c.contest_id , c.hacker_id,c.name,
COALESCE(SUM(ags.sum_total_submission),0),
COALESCE(SUM(ags.sum_total_accept_submission),0),
COALESCE(SUM(agv.sum_total_views),0),
COALESCE(SUM(agv.sum_total_unique_views),0)
from 
Contests as c join Colleges as col on c.contest_id = col.contest_id
join Challenges as chal on col.college_id = chal.college_id
left join Agg_Submission as ags on chal.challenge_id = ags.challenge_id
left join Agg_Stats as agv on chal.challenge_id = agv.challenge_id
GROUP BY c.contest_id , c.hacker_id , c.name
HAVING COALESCE(SUM(ags.sum_total_submission),0)+
COALESCE(SUM(ags.sum_total_accept_submission),0)+
COALESCE(SUM(agv.sum_total_views),0)+
COALESCE(SUM(agv.sum_total_unique_views),0) > 0
order by c.contest_id asc
-- Câu 2 : 15 Days of Learning SQL
WITH 
-- -------------------------------------------------------------
-- NHÁNH 1: Đếm số hacker nộp bài liên tục từ ngày đầu tiên
-- -------------------------------------------------------------
-- Bước 1.1: Đếm số ngày NỘP BÀI DUY NHẤT của mỗi hacker tính TỪ ĐẦU cho đến ngày S1.submission_date
Hacker_Cumulative_Days AS (
    SELECT 
        s1.submission_date,
        s1.hacker_id,
        COUNT(DISTINCT s2.submission_date) AS days_submitted
    FROM (SELECT DISTINCT submission_date, hacker_id FROM Submissions) s1
    JOIN (SELECT DISTINCT submission_date, hacker_id FROM Submissions) s2 
      ON s2.hacker_id = s1.hacker_id 
     AND s2.submission_date <= s1.submission_date
    GROUP BY s1.submission_date, s1.hacker_id
),

-- Bước 1.2: Lọc các hacker có số ngày nộp bằng đúng số ngày đã trôi qua kể từ 2016-03-01
Consistent_Hackers_Count AS (
    SELECT 
        submission_date,
        COUNT(hacker_id) AS total_consistent_hackers
    FROM Hacker_Cumulative_Days
    -- DATEDIFF + 1 tính ra số ngày lý thuyết kể từ ngày bắt đầu 2016-03-01
    WHERE days_submitted = DATEDIFF(day, '2016-03-01', submission_date) + 1
    GROUP BY submission_date
),

-- -------------------------------------------------------------
-- NHÁNH 2: Tìm Top 1 Hacker có số bài nộp nhiều nhất mỗi ngày
-- -------------------------------------------------------------
-- Bước 2.1: Đếm tổng số bài nộp của mỗi hacker trong từng ngày
Daily_Submission_Counts AS (
    SELECT 
        submission_date,
        hacker_id,
        COUNT(submission_id) AS sub_count
    FROM Submissions
    GROUP BY submission_date, hacker_id
),

-- Bước 2.2: Xếp hạng Hacker theo số bài nộp giảm dần, hacker_id tăng dần
Ranked_Daily_Hackers AS (
    SELECT 
        submission_date,
        hacker_id,
        ROW_NUMBER() OVER (
            PARTITION BY submission_date 
            ORDER BY sub_count DESC, hacker_id ASC
        ) AS rnk
    FROM Daily_Submission_Counts
)

-- -------------------------------------------------------------
-- BƯỚC CUỐI: Ghép 2 nhánh lại với bảng Hackers để lấy tên
-- -------------------------------------------------------------
SELECT 
    c.submission_date,
    c.total_consistent_hackers,
    r.hacker_id,
    h.name
FROM Consistent_Hackers_Count c
JOIN Ranked_Daily_Hackers r 
  ON c.submission_date = r.submission_date AND r.rnk = 1
JOIN Hackers h 
  ON r.hacker_id = h.hacker_id
ORDER BY c.submission_date ASC;
-- Câu 3 : Department Top Three Salaries 
WITH RankedSalaries AS (
    SELECT 
        d.name AS Department,
        e.name AS Employee,
        e.salary AS Salary,
        DENSE_RANK() OVER (
            PARTITION BY e.departmentId 
            ORDER BY e.salary DESC
        ) AS rnk
    FROM Employee e
    JOIN Department d ON e.departmentId = d.id
)
SELECT Department, Employee, Salary
FROM RankedSalaries
WHERE rnk <= 3;
-- Câu 4 : Trips and Users
WITH TbUsersNotBanned AS (
    SELECT status, request_at
    FROM Trips
    WHERE client_id IN (SELECT users_id FROM Users WHERE banned = 'No')
      AND driver_id IN (SELECT users_id FROM Users WHERE banned = 'No')
      AND request_at BETWEEN '2013-10-01' AND '2013-10-03' 
)
SELECT 
        request_at AS Day,
        
        CAST(
            SUM(CASE WHEN status LIKE 'cancelled%' THEN 1.0 ELSE 0 END) 
            / COUNT(*) as
            DECIMAL(12,2)
        ) AS 'Cancellation Rate'
    FROM TbUsersNotBanned
    GROUP BY request_at
--Câu 5: Human Traffic of Stadium
-- Viết chương trình để hiển thị các bản ghi có từ ba hàng trở lên với ID liên tiếp, và số người trong mỗi hàng lớn hơn hoặc bằng 100. Trả về bảng kết quả được sắp xếp theo ngày truy cập theo thứ tự tăng dần. Định dạng kết quả được thể hiện trong ví dụ sau.
with cte as (select 
    id, 
    LEAD(id,1) over(order by id asc) as next,
    Lead(id,2) over(order by id asc) as next2
    from Stadium 
    where people >=100)
 , cte2 as (  select id ,
    next,next2
    from cte where id=next-1 and id = next2-2 )

select distinct s.id,s.visit_date,s.people from stadium s join cte2 on s.id = cte2.id or s.id = cte2.next or s.id =cte2.next2
    order by s.id asc
    --C2 : id-row_number(): tách từng nhóm nếu liên tiếp thì nằm trong 1 nhóm nếu không liên tiếp bị tách ra 1 nhóm khác 
    WITH Filtered AS (
    SELECT 
        id, 
        visit_date, 
        people,
        id - ROW_NUMBER() OVER (ORDER BY id ASC) AS grp --gộp nhóm liên tiếp
    FROM Stadium
    WHERE people >= 100
),
Grouped AS (
    SELECT *, COUNT(*) OVER (PARTITION BY grp) AS cnt --đếm số lượng trong nhóm đó 
    FROM Filtered
)
SELECT id, visit_date, people
FROM Grouped
where cnt >=3 --nhóm nào có hơn 3 dòng thì lấy giá trị
order by id
--Câu 6: Find Category Recommendation Pairs
-- Amazon muốn hiểu rõ hành vi mua sắm trên các danh mục sản phẩm. 
-- Hãy viết một giải pháp cho bài toán: Tìm tất cả các cặp danh mục (trong đó danh mục 1 < danh mục 2) 
-- Đối với mỗi cặp danh mục, xác định số lượng khách hàng duy nhất đã mua sản phẩm từ cả hai danh mục. 
-- Một cặp danh mục được coi là có thể báo cáo nếu có ít nhất 3 khách hàng khác nhau đã mua sản phẩm từ cả hai danh mục. 
-- Trả về bảng kết quả gồm các cặp danh mục có thể báo cáo được sắp xếp theo số lượng khách hàng giảm dần, và trong trường hợp có số lượng bằng nhau, sắp xếp theo danh mục 1 tăng dần theo thứ tự từ điển, sau đó theo danh mục 2 tăng dần.
with cte as (
    select distinct
        pp.user_id,
        pi.category
        from ProductPurchases pp join ProductInfo pi 
        on pp.product_id = pi.product_id 

)
SELECT 
    c1.category AS category1,
    c2.category AS category2,
    COUNT(c1.user_id) AS customer_count
FROM cte c1
JOIN cte c2 
    ON c1.user_id = c2.user_id 
   AND c1.category < c2.category
GROUP BY c1.category, c2.category
HAVING COUNT(c1.user_id) >= 3
ORDER BY 
    customer_count DESC, 
    category1 ASC, 
    category2 ASC;
--Câu 7 : Find Zombie Sessions
-- Viết một giải pháp để xác định các phiên "ma", tức là các phiên mà người dùng có vẻ hoạt động nhưng lại thể hiện các hành vi bất thường. 
-- Một phiên được coi là phiên "ma" nếu đáp ứng TẤT CẢ các tiêu chí sau: 
-- Thời lượng phiên hơn 30 phút. 
-- Có ít nhất 5 sự kiện cuộn trang. 
-- Tỷ lệ nhấp chuột trên cuộn trang nhỏ hơn 0,20. 
-- Không có giao dịch mua nào được thực hiện trong phiên đó. 
-- Trả về bảng kết quả được sắp xếp theo số lần cuộn trang giảm dần, sau đó theo ID phiên tăng dần.
with cte as (select user_id,
        session_id,
        DATEDIFF(minute,MIN(event_timestamp),MAX(event_timestamp)) as minute,
        SUM(CASE WHEN event_type= 'scroll'then 1 else 0 end) as count_scroll,
        SUM(CASE WHEN event_type='click' then 1  else 0 end) as count_click,
        SUM(Case when event_type='purchase' then 1 else 0 end) as count_purchase

from app_events 
group by user_id , session_id)
select session_id ,
        user_id ,
        minute as session_duration_minutes,
        count_scroll as scroll_count
from cte 
where minute > 30
and count_scroll >= 5
and count_click*1.0/count_scroll,2 < 0.20
and count_purchase = 0
order by scroll_count desc , session_id asc
--Câu 8: Find Invalid IP Addresses
-- Viết chương trình để tìm các địa chỉ IP không hợp lệ. 
-- Một địa chỉ IPv4 không hợp lệ nếu đáp ứng bất kỳ điều kiện nào sau đây: 
-- Chứa các số lớn hơn 255 trong bất kỳ octet nào
--  Có số 0 đứng đầu trong bất kỳ octet nào (ví dụ: 01.02.03.04) 
--  Có ít hơn hoặc nhiều hơn 4 octet 
--  Trả về bảng kết quả được sắp xếp theo invalid_count và ip theo thứ tự giảm dần.
SELECT 
    ip,
    COUNT(*) AS invalid_count
FROM logs
WHERE 
    -- 1. Lỗi không đúng 4 octets (không đúng 3 dấu chấm)
    LEN(ip) - LEN(REPLACE(ip, '.', '')) <> 3
    
    -- 2. Lỗi ký tự không hợp lệ hoặc chứa leading zeros (ví dụ '01', '00')
    OR PARSENAME(ip, 4) LIKE '%[^0-9]%' OR (LEN(PARSENAME(ip, 4)) > 1 AND PARSENAME(ip, 4) LIKE '0%')
    OR PARSENAME(ip, 3) LIKE '%[^0-9]%' OR (LEN(PARSENAME(ip, 3)) > 1 AND PARSENAME(ip, 3) LIKE '0%')
    OR PARSENAME(ip, 2) LIKE '%[^0-9]%' OR (LEN(PARSENAME(ip, 2)) > 1 AND PARSENAME(ip, 2) LIKE '0%')
    OR PARSENAME(ip, 1) LIKE '%[^0-9]%' OR (LEN(PARSENAME(ip, 1)) > 1 AND PARSENAME(ip, 1) LIKE '0%')
    
    -- 3. Lỗi octet vượt quá 255
    OR CAST(PARSENAME(ip, 4) AS INT) > 255
    OR CAST(PARSENAME(ip, 3) AS INT) > 255
    OR CAST(PARSENAME(ip, 2) AS INT) > 255
    OR CAST(PARSENAME(ip, 1) AS INT) > 255
GROUP BY ip
ORDER BY 
    invalid_count DESC,
    ip DESC;
--Câu 9: Most Common Course Pairs
-- Viết một giải pháp để xác định lộ trình thành thạo kỹ năng bằng cách phân tích trình tự hoàn thành khóa học của những sinh viên xuất sắc: 
-- Chỉ xem xét những sinh viên xuất sắc (những sinh viên đã hoàn thành ít nhất 5 khóa học với điểm trung bình từ 4 trở lên). 
-- Đối với mỗi sinh viên xuất sắc, hãy xác định trình tự các khóa học mà họ đã hoàn thành theo thứ tự thời gian. 
-- Tìm tất cả các cặp khóa học liên tiếp (Khóa A → Khóa B) mà những sinh viên này đã học. 
-- Trả về tần suất của các cặp khóa học, xác định những chuyển đổi khóa học nào phổ biến nhất trong số những sinh viên đạt thành tích cao. 
-- Trả về bảng kết quả được sắp xếp theo tần suất của các cặp khóa học theo thứ tự giảm dần và sau đó theo tên khóa học đầu tiên và tên khóa học thứ hai theo thứ tự tăng dần.
WITH HighAchievers AS (
    SELECT user_id
    FROM course_completions
    GROUP BY user_id
    HAVING COUNT(DISTINCT course_id) >= 5 
       AND AVG(CAST(course_rating AS DECIMAL(3,2))) >= 4.0
),
CourseSequences AS (
    SELECT 
        c.course_name AS first_course,
        LEAD(c.course_name) OVER (
            PARTITION BY c.user_id 
            ORDER BY c.completion_date ASC, c.course_id ASC
        ) AS second_course
    FROM course_completions c
    INNER JOIN HighAchievers h ON c.user_id = h.user_id
)
SELECT 
    first_course,
    second_course,
    COUNT(*) AS transition_count
FROM CourseSequences
WHERE second_course IS NOT NULL
GROUP BY first_course, second_course
ORDER BY 
    transition_count DESC,
    first_course ASC,
    second_course ASC;
--Câu 10:
WITH RankedSessions AS (
    SELECT 
        student_id,
        subject,
        session_date,
        hours_studied,
        LAG(session_date) OVER (PARTITION BY student_id ORDER BY session_date) AS prev_date
    FROM study_sessions
),
IslandChain AS (
    SELECT 
        student_id,
        subject,
        session_date,
        hours_studied,
        SUM(CASE WHEN DATEDIFF(day, prev_date, session_date) > 2 THEN 1 ELSE 0 END) 
            OVER (PARTITION BY student_id ORDER BY session_date) AS chain_id
    FROM RankedSessions
),
SequenceData AS (
    SELECT 
        student_id,
        chain_id,
        subject,
        session_date,
        hours_studied,
        ROW_NUMBER() OVER (PARTITION BY student_id, chain_id ORDER BY session_date) AS pos
    FROM IslandChain
),
-- Tách riêng đếm số môn duy nhất (unique_in_cycle) bằng GROUP BY để tránh lỗi DISTINCT OVER
UniqueSubjectCount AS (
    SELECT 
        student_id, 
        chain_id, 
        COUNT(DISTINCT subject) AS total_unique_subjects,
        COUNT(*) AS total_sessions,
        SUM(hours_studied) AS total_hours
    FROM SequenceData
    GROUP BY student_id, chain_id
),
PossibleCycles AS (
    SELECT 
        s1.student_id,
        s1.chain_id,
        k_table.k AS cycle_length,
        u.total_unique_subjects,
        u.total_sessions,
        u.total_hours
    FROM SequenceData s1
    JOIN UniqueSubjectCount u 
      ON s1.student_id = u.student_id AND s1.chain_id = u.chain_id
    CROSS JOIN (VALUES (3), (4), (5), (6), (7), (8), (9), (10)) AS k_table(k)
    LEFT JOIN SequenceData s2 
        ON s1.student_id = s2.student_id 
       AND s1.chain_id = s2.chain_id 
       AND s1.pos = s2.pos + k_table.k
    WHERE k_table.k >= 3
      AND (s1.pos <= k_table.k OR s1.subject = s2.subject)
)
SELECT 
    p.student_id,
    st.student_name,
    p.cycle_length,
    p.total_study_hours
FROM (
    SELECT 
        student_id,
        cycle_length,
        MAX(total_hours) AS total_study_hours,
        ROW_NUMBER() OVER (
            PARTITION BY student_id 
            ORDER BY cycle_length DESC, MAX(total_hours) DESC
        ) AS rn
    FROM PossibleCycles
    GROUP BY student_id, chain_id, cycle_length, total_unique_subjects, total_sessions
    HAVING total_unique_subjects >= cycle_length
       AND total_sessions >= 2 * cycle_length
       AND total_sessions % cycle_length = 0
       AND COUNT(*) = total_sessions
) p
JOIN students st ON p.student_id = st.student_id
WHERE p.rn = 1
ORDER BY p.cycle_length DESC, p.total_study_hours DESC;
--Câu 11: Active User Retention
SELECT 
  EXTRACT(MONTH FROM curr_month.event_date) AS month,
  COUNT(DISTINCT curr_month.user_id) AS monthly_active_users
FROM user_actions AS curr_month
JOIN user_actions AS last_month
  ON curr_month.user_id = last_month.user_id
  AND EXTRACT(MONTH FROM last_month.event_date) = EXTRACT(MONTH FROM curr_month.event_date) - 1
  AND EXTRACT(YEAR FROM last_month.event_date) = EXTRACT(YEAR FROM curr_month.event_date)
WHERE EXTRACT(MONTH FROM curr_month.event_date) = 7
  AND EXTRACT(YEAR FROM curr_month.event_date) = 2022 
GROUP BY EXTRACT(MONTH FROM curr_month.event_date)
--Câu 12 :Y-on-Y Growth Rate
--C1: dùng self join
WITH yearly_summary AS (
  
  SELECT 
    product_id,
    EXTRACT(YEAR FROM transaction_date) AS txn_year,
    SUM(spend) AS total_spend
  FROM user_transactions
  GROUP BY product_id, EXTRACT(YEAR FROM transaction_date)
),

 cte as (SELECT curr_year.product_id,curr_year.txn_year AS current_year,
    curr_year.total_spend AS curr_spend,
    prev_year.total_spend AS prev_spend
  FROM yearly_summary curr_year
  LEFT JOIN yearly_summary prev_year 
    ON curr_year.product_id = prev_year.product_id
   AND curr_year.txn_year - 1 = prev_year.txn_year
   )
SELECT 
  current_year,
  product_id,
  curr_spend,
  prev_spend AS prev_year_spend,
  ROUND((curr_spend - prev_spend) * 100.0 / prev_spend, 2) AS yoy_rate
FROM cte
ORDER BY product_id, current_year
--C2: dùng LAG window function
WITH yearly_spend AS (
  SELECT 
    EXTRACT(YEAR FROM transaction_date) AS year,
    product_id,
    SUM(spend) AS curr_year_spend
  FROM user_transactions
  GROUP BY 
    EXTRACT(YEAR FROM transaction_date),
    product_id
)

SELECT 
  year,
  product_id,
  curr_year_spend,
  LAG(curr_year_spend) OVER (
    PARTITION BY product_id 
    ORDER BY year
  ) AS prev_year_spend,
  ROUND(
    (curr_year_spend - LAG(curr_year_spend) OVER (PARTITION BY product_id ORDER BY year)) 
    * 100.0 
    / LAG(curr_year_spend) OVER (PARTITION BY product_id ORDER BY year)
  , 2) AS yoy_rate
FROM yearly_spend;
--Câu 13: Maximize Prime Item Inventory
WITH summary AS (
    -- Bước 1: Tính kích thước và số lượng mặt hàng của 1 combo batch theo từng loại
    SELECT 
        item_type,
        SUM(square_footage) AS total_sqft,
        COUNT(*) AS item_count
    FROM inventory
    GROUP BY item_type
),
prime_calc AS (
    -- Bước 2: Tính số lô Prime tối đa và diện tích Prime chiếm dụng
    SELECT 
        item_type,
        total_sqft,
        item_count,
        FLOOR(500000 / total_sqft) AS prime_batches,
        FLOOR(500000 / total_sqft) * item_count AS prime_item_count,
        FLOOR(500000 / total_sqft) * total_sqft AS prime_occupied_sqft
    FROM summary
    WHERE item_type = 'prime_eligible'
)
-- Bước 3: Ghép kết quả đầu ra cho cả 2 nhóm prime_eligible và not_prime
SELECT 
    'prime_eligible' AS item_type,
    prime_item_count AS item_count
FROM prime_calc

UNION ALL

SELECT 
    'not_prime' AS item_type,
    FLOOR((500000 - (SELECT prime_occupied_sqft FROM prime_calc)) / total_sqft) * item_count AS item_count
FROM summary
WHERE item_type = 'not_prime';
--Câu 14: Median Google Search Frequency
WITH summary AS (
  SELECT 
    searches,
    num_users,
    -- Tổng dồn từ thấp đến cao
    SUM(num_users) OVER (ORDER BY searches ASC) AS cum_asc,
    -- Tổng dồn từ cao đến thấp
    SUM(num_users) OVER (ORDER BY searches DESC) AS cum_desc,
    -- Tổng tất cả người dùng
    SUM(num_users) OVER () AS total_users
  FROM search_frequency
)
SELECT 
  ROUND(AVG(searches)::numeric, 1) AS median
FROM summary
WHERE cum_asc >= total_users / 2.0
  AND cum_desc >= total_users / 2.0
--Câu 14: Advertiser Status
SELECT COALESCE(a.user_id,d.user_id) as user_id
,
CASE WHEN d.paid is null then 'CHURN' 
WHEN d.paid IS NOT NULL AND a.status IN ('NEW','EXISTING','RESURRECT') THEN 'EXISTING'
    WHEN d.paid IS NOT NULL AND a.status = 'CHURN' THEN 'RESURRECT'
    WHEN d.paid IS NOT NULL AND a.status IS NULL THEN 'NEW' end as new_status FROM advertiser as a full outer join daily_pay d 
on a.user_id = d.user_id
order by user_id
--Câu 15: 3-Topping Pizzas
SELECT 
  CONCAT(p1.topping_name, ',', p2.topping_name, ',', p3.topping_name) AS pizza,
  p1.ingredient_cost + p2.ingredient_cost + p3.ingredient_cost AS total_cost
FROM pizza_toppings AS p1
INNER JOIN pizza_toppings AS p2
  ON p1.topping_name < p2.topping_name 
INNER JOIN pizza_toppings AS p3
  ON p2.topping_name < p3.topping_name 
ORDER BY total_cost DESC, pizza;
--Câu 16: Consecutive Filing Years
-- dùng island and gap
with island_taxes as (SELECT * ,
EXTRACT(YEAR from filing_date) - (ROW_NUMBER() over(partition by user_id order by  EXTRACT(YEAR FROM filing_date)))::int as group_year
FROM filed_taxes
WHERE product LIKE N'%TurboTax%' )
,
gap_taxes as (
SELECT user_id ,
COUNT(*) as consecutive_year
from island_taxes 
group by user_id, group_year
)
select distinct user_id 
from gap_taxes
where consecutive_year >=3
order by user_id
--Câu 17: Marketing Touch Streak
WITH week_events AS (
  SELECT 
    event_id,
    contact_id,
    event_type,
    DATE_TRUNC('week', event_date) AS current_week,
    LAG(DATE_TRUNC('week', event_date)) OVER (
      PARTITION BY contact_id 
      ORDER BY DATE_TRUNC('week', event_date)
    ) AS lag_week,
    LEAD(DATE_TRUNC('week', event_date)) OVER (
      PARTITION BY contact_id 
      ORDER BY DATE_TRUNC('week', event_date)
    ) AS lead_week
  FROM marketing_touches
),
valid_contacts AS (
  SELECT DISTINCT contact_id
  FROM week_events
  WHERE 
    
    (lag_week = current_week - INTERVAL '1 week' 
     AND lead_week = current_week + INTERVAL '1 week')
)
SELECT DISTINCT c.email
FROM valid_contacts v
JOIN marketing_touches m ON v.contact_id = m.contact_id
JOIN crm_contacts c ON v.contact_id = c.contact_id
WHERE m.event_type = 'trial_request'
--Câu 18: Patient Support Analysis (Part 3)
WITH NextCallInfo AS (
  SELECT 
    policy_holder_id,
    call_date,
    LEAD(call_date) OVER (
      PARTITION BY policy_holder_id 
      ORDER BY call_date
    ) AS next_call_date
  FROM callers
)

SELECT 
  COUNT(DISTINCT policy_holder_id) AS policy_holder_count
FROM NextCallInfo
WHERE next_call_date IS NOT NULL
  AND next_call_date - call_date <= INTERVAL '7 days'
-- Câu 19: Patient Support Analysis (Part 4)
with cte as (SELECT COUNT(case_id) as curr_mth_calls,
EXTRACT(YEAR from call_date) as yr,
EXTRACT(MONTH from call_date) as mth,
LAG(COUNT(case_id)) over(order by EXTRACT(YEAR from call_date),  EXTRACT(MONTH from call_date)) as prev_mth_calls
FROM callers
where call_duration_secs > 300
GROUP BY
EXTRACT(YEAR from call_date),
EXTRACT(MONTH from call_date))
select yr,
mth,
ROUND((curr_mth_calls-prev_mth_calls)*100.0/prev_mth_calls,1) as long_calls_growth_pct
from cte
order by yr, mth
--Câu 20: Repeated Payments
with cte as (
SELECT
     transaction_id , merchant_id, credit_card_id, amount, transaction_timestamp,
LAG(transaction_timestamp) over(partition by  merchant_id, credit_card_id, amount 
ORDER BY transaction_timestamp ) as prev_transaction_time
FROM transactions)
select COUNT(*) as payment_count 
from cte 
where prev_transaction_time is not null 
and  EXTRACT(EPOCH FROM (transaction_timestamp - prev_transaction_time)) / 60 <=10
-- Câu 21: Reactivated Users
--C1: dùng not exists
SELECT 
    EXTRACT(MONTH FROM curr_month.login_date) AS mth,
    COUNT(DISTINCT curr_month.user_id) AS reactivated_users
FROM user_logins AS curr_month
WHERE NOT EXISTS (
    SELECT 1 
    FROM user_logins AS last_month
    WHERE last_month.user_id = curr_month.user_id
      AND EXTRACT(MONTH FROM last_month.login_date) = EXTRACT(MONTH FROM curr_month.login_date - INTERVAL '1 month')
      AND EXTRACT(YEAR FROM last_month.login_date) = EXTRACT(YEAR FROM curr_month.login_date - INTERVAL '1 month')
)
GROUP BY EXTRACT(MONTH FROM curr_month.login_date)
ORDER BY mth;
--C2: dùng LAG()
WITH user_active_months AS (
    -- Bước 1: Lấy các tháng duy nhất mà user có hoạt động
    SELECT DISTINCT
        user_id,
        DATE_TRUNC('month', login_date) AS active_month
    FROM user_logins
),
user_gaps AS (
    -- Bước 2: Lấy tháng hoạt động liền trước của user đó
    SELECT 
        user_id,
        active_month,
        LAG(active_month) OVER (
            PARTITION BY user_id 
            ORDER BY active_month
        ) AS prev_active_month
    FROM user_active_months
)
-- Bước 3: Lọc những trường hợp khoảng cách > 1 tháng (hoặc không có tháng trước đó)
SELECT 
    EXTRACT(MONTH FROM active_month) AS mth,
    COUNT(DISTINCT user_id) AS reactivated_users
FROM user_gaps
WHERE prev_active_month IS NULL 
   OR active_month > prev_active_month + INTERVAL '1 month'
GROUP BY active_month
ORDER BY mth;
--Câu 22 : Senior Managers
SELECT 
  managers.manager_name,
  COUNT(DISTINCT managers.emp_id) AS direct_reportees
FROM employees
JOIN employees AS managers
  ON employees.manager_id = managers.emp_id
JOIN employees AS senior_managers
  ON managers.manager_id = senior_managers.emp_id
GROUP BY managers.manager_name
ORDER BY direct_reportees DESC;
--C2:
WITH managers AS (
    -- Bước 1: Tìm danh sách tất cả các manager_id (những người có ít nhất 1 cấp dưới)
    SELECT DISTINCT manager_id
    FROM employees
    WHERE manager_id IS NOT NULL
),

potential_senior_managers AS (
    -- Bước 2a: Tìm người quản lý ít nhất 1 Manager khác
    SELECT manager_id AS sm_id
    FROM employees
    WHERE emp_id IN (SELECT manager_id FROM managers)
    GROUP BY manager_id
    HAVING COUNT(DISTINCT emp_id) >= 1
),

invalid_senior_managers AS (
    -- Bước 2b: Loại các Senior Manager mà cấp dưới trực tiếp CŨNG LÀ một Senior Manager
    SELECT DISTINCT manager_id AS sm_id
    FROM employees
    WHERE emp_id IN (SELECT sm_id FROM potential_senior_managers)
)

-- Bước 3: Đếm số lượng báo cáo trực tiếp cho từng Senior Manager hợp lệ
SELECT 
    manager_name AS senior_manager_name,
    COUNT(emp_id) AS direct_reports_count
FROM employees
WHERE manager_id IN (
    SELECT sm_id FROM potential_senior_managers
    EXCEPT
    SELECT sm_id FROM invalid_senior_managers
)
GROUP BY manager_id, manager_name
ORDER BY direct_reports_count DESC, manager_name ASC;
--Câu 23:
SELECT
  COUNT(weight) as patients_in_group,
  floor(weight / 10) * 10 as weight_group
FROM patients
group by floor(weight / 10) * 10
order by weight_group desc
--Câu 24:
SELECT
  patient_id,
  weight,
  height,
  CASE
    when (weight / power((height / 100.0), 2)) >= 30 then 1
    else 0
  end as isObese
FROM patients
--Câu 25:
select
  p.patient_id,
  p.first_name,
  p.last_name,
  d.specialty
from patients p
  join admissions a on p.patient_id = a.patient_id
  join doctors d on a.attending_doctor_id = d.doctor_id
where
  a.diagnosis = 'Epilepsy'
  and d.first_name = 'Lisa'
--Câu 26:
select
  distinct p.patient_id,
  CONCAT(
    p.patient_id,
    LEN(p.last_name),
    year(birth_date)
  ) as temp_password
from patients p
  join admissions a on p.patient_id = a.patient_id
--Câu 27:
with cte as (
    select
      *,
      case
        when patient_id % 2 = 0 then 'Yes'
        else 'No'
      end as insurance
    from admissions
  )
select
  insurance as has_insurance,
  SUM(
    CASE
      WHEN insurance = 'No' THEN 50
      ELSE 10
    END
  ) as cost_after_insurance
from cte
group by insurance
--Câu 28:
select pn.province_name
from patients p
  join province_names pn on p.province_id = pn.province_id
group by pn.province_name
having
  SUM(
    CASE
      WHEN p.gender = 'M' then 1
      else 0
    end
  ) > SUM(
    CASE
      when p.gender = 'F' THEN 1
      else 0
    end
  )
--Câu 29:
SELECT *
FROM patients
where
  first_name LIKE '__r%'
  And gender = 'F'
  AND month(birth_date) in(2, 5, 12)
  and weight >= 60
  and weight <= 80
  and patient_id % 2 != 0
  and city = 'Kingston'
--Câu 30:
SELECT
  CONCAT(
    ROUND(
      (
        COUNT(
          CAse
            when gender = 'M' then 1.0
          end
        ) * 1.0 / COUNT(gender)
      ) * 100.0,
      2
    ),
    '%'
  ) as percent_of_male_patients
FROM patients
--Câu 31:
with cte as (
    SELECT
      admission_date,
      COUNT(*) as count_admission
    FROM admissions
    group by admission_date
  )
select
  admission_date,
  count_admission as admission_day,
  count_admission - lag(count_admission) over(
    order by
      admission_date
  ) as admission_count_change
from cte
--Câu 32:
select province_name
from province_names
order by
  (
    case
      when province_name = 'Ontario' then 0
      else 1
    end
  ),
  province_name asc
--Câu 33:
SELECT
  d.doctor_id,
  CONCAT(d.first_name, " ", d.last_name) as doctor_name,
  specialty,
  year(a.admission_date) selected_year,
  COUNT(a.patient_id) total_admissions
FROM admissions a
  RIGHT join doctors d on a.attending_doctor_id = d.doctor_id
group by
  year(a.admission_date),
  d.doctor_id
order by
  doctor_id, selected_year
  --Câu 34 :
  SELECT
  e.first_name,
  e.last_name,
  COUNT(o.order_id) As num_orders,
  (
    CASE
      WHEN o.shipped_date <= o.required_date THEN 'On Time'
      WHEN o.shipped_date > o.required_date THEN 'Late'
      WHEN o.shipped_date is null THEN 'Not Shipped'
    END
  ) AS shipped
FROM orders o
  JOIN employees e ON e.employee_id = o.employee_id
GROUP BY
  e.first_name,
  e.last_name,
  shipped
ORDER BY
  e.last_name,
  e.first_name,
  num_orders DESC
--Câu 35:
select
  YEAR(o.order_date) as order_year,
  ROUND(
    SUM(
      p.unit_price * 1.0 * od.quantity * od.discount
    ),
    2
  ) as discount_amount
from orders o
  join order_details od on o.order_id = od.order_id
  join products p on od.product_id = p.product_id
GROUP BY YEAR(o.order_date)
order by order_year desc
--Câu 36: Compressed Median
SELECT DISTINCT PERCENTILE_CONT(0.5) 
    WITHIN GROUP (ORDER BY salary) 
    OVER () AS MedianValue
FROM Alibaba_Employees;
--Câu 37: Average Vacant Days
with tbl_nxt_booking as (select listing_id,
      booking_start,
      booking_end,
      LEAD(booking_start) over(partition by listing_id order by booking_start) as next_booking
from airbnb_search_details)
, tbl_date_pending as  (select listing_id,
      DATEDIFF(day, booking_end, next_booking) as day_pending
from tbl_nxt_booking
where next_booking is not null)
select listing_id ,
      AVG(day_pending) as average_vacant_days
      from tbl_date_pending
--Câu 38: Etsy — Same Week Purchases
SELECT
    ROUND(
        COUNT(DISTINCT s.user_id) * 100.0
        / (SELECT COUNT(*) FROM signups),
        2
    ) AS same_week_purchases_pct
FROM signups s
JOIN user_purchases u
    ON u.user_id = s.user_id
   AND u.purchase_date >= s.signup_date
   AND u.purchase_date <= s.signup_date + INTERVAL '7 days'
--Câu 39: Apple — Follow-Up Airpod Percentage
with cte as (
  select COUNT(distinct e_buy_ip.user_id) as total_buy_ip_airpod
from events e_buy_ip join events e_buy_airpod on 
e_buy_ip.user_id = e_buy_airpod.user_id 
and e_buy_ip.event_type='Buy IPhone' 
and e_buy_airpod.event_type='Buy Airpods' 
and e_buy_ip.event_date < e_buy_airpod.event_date
) 
select ROUND(total_buy_ip_airpod*100.0/
        (select  COUNT(distinct Case when event_type='Buy IPhone' then user_id end) 
        from events)
        ,2) as percentage
from cte
--Câu 40: FAANG Underperforming Stocks Part 3
WITH monthly_close AS (
    SELECT
        ticker,
        DATE_TRUNC('month', date) AS month,
        close,
        ROW_NUMBER() OVER (
            PARTITION BY ticker, DATE_TRUNC('month', date)
            ORDER BY date DESC
        ) AS rn
    FROM stock_prices
),
monthly_price AS (
    SELECT
        ticker,
        month,
        close,
        LAG(close) OVER (
            PARTITION BY ticker
            ORDER BY month
        ) AS pre_close
    FROM monthly_close
    WHERE rn = 1
)
SELECT DISTINCT ticker
FROM monthly_price
WHERE pre_close IS NOT NULL
  AND close < pre_close;
--Câu 41: User Concurrent Sessions
--Dùng bài toán đếm người ra vào phòng thay vì đếm overlap thì chuyển bài toán sang tại thời điểm đó đang có bao nhiêu 
--session chạy mà chưa kết thúc
WITH events AS (
    SELECT
        user_id,
        session_start AS event_time,
        1 AS delta
    FROM user_sessions

    UNION ALL

    SELECT
        user_id,
        session_end AS event_time,
        -1 AS delta
    FROM user_sessions
),
concurrent AS (
    SELECT
        user_id,
        event_time,
        SUM(delta) OVER (
            PARTITION BY user_id
            ORDER BY event_time, delta
        ) AS concurrent_sessions
    FROM events
)
SELECT
    user_id,
    MAX(concurrent_sessions) AS max_concurrent_sessions
FROM concurrent
GROUP BY user_id;
--Câu 42: Monthly Merchant Balance
with cte as (
  select transaction_date,
        SUM(CASE WHEN type='deposit' then amount else -amount end) total_amount_day
  from transactions 
  group by transaction_date
  order by transaction_date
)
select transaction_date,
      SUM(total_amount_day) over(partition by YEAR(transaction_date),MONTH(transaction_date) order by transaction_date) as balance 
      --qua tháng reset về 0 bằng cách partition by năm, tháng để cộng dồn tính trong khoảng tháng và năm đó qua tháng sẽ là partition khác
from cte
--Câu 43: Bad Delivery Rate
with cte as (
  select c.customer_id,
        o.order_id,
        o.trip_id,
        o.order_timestamp,
        o.status
  from customers c join orders o on c.customer_id = o.customer_id 
  where c.signup_timestamp >= '2022-06-01'
      AND c.signup_timestamp < '2022-07-01' and o.order_timestamp >= c.signup_timestamp and o.order_timestamp < c.signup_timestamp  + INTERVAL '14 days'
)
select ROUND(100.0*COUNT(
  CASE
 WHEN  cte.status in ('completed incorrectly','never received') 
      or t.estimated_delivery_timestamp < t.actual_delivery_timestamp 
      then 1 end
      )
        / COUNT(*) from cte,2)
from cte join trips t on cte.trip_id = t.trip_id
--Câu 44: Page Recommendation
WITH AllFriends AS (
    -- Tạo quan hệ bạn bè 2 chiều
    SELECT user1_id AS user_id, user2_id AS friend_id FROM Friendship
    UNION
    SELECT user2_id AS user_id, user1_id AS friend_id FROM Friendship
),
FriendLikes AS (
    -- Lấy danh sách trang mà bạn bè của user đã thích và đếm số lượng bạn thích
    SELECT 
        f.user_id,
        l.page_id,
        COUNT(DISTINCT f.friend_id) AS friends_likes
    FROM AllFriends f
    JOIN Likes l ON f.friend_id = l.user_id
    GROUP BY f.user_id, l.page_id
)
-- Chọn các trang được đề xuất nhưng loại bỏ trang user đã thích
SELECT 
    fl.user_id,
    fl.page_id,
    fl.friends_likes
FROM FriendLikes fl
WHERE NOT EXISTS (
    SELECT 1 
    FROM Likes l 
    WHERE l.user_id = fl.user_id 
      AND l.page_id = fl.page_id
);
--Câu 45: Facebook – Event Friend Recommendations
--C1
  select fs.user_a_id,
        fs.user_b_id
  from  friendship_status fs join event_rsvp e1 
  on fs.user_a_id = e1.user_id join event_rsvp e2 
  on fs.user_b_id = e2.user_id
  and e1.event_type = 'private'
  and e1.attendance_status in ('going','maybe')
  and e2.event_type = 'private'
  and e2.attendance_status in ('going','maybe')
  AND e1.event_id = e2.event_id
  where fs.status = 'not_friends'
  group by fs.user_a_id , fs.user_b_id
  having COUNT(*) >= 2
  order by fs.user_a_id,fs.user_b_id
--C2: thực hiện việc lọc dữ liệu event trươc
with valid_rsvp as (
  select 
    user_id,
    event_id,
  from event_rsvp 
  where event_type='private' and attendance_status in('going','maybe')
 )
 select fs.user_a_id,
        fs.user_b_id,
from friendship_status fs join valid_rsvp v1 
on fs.user_a_id = v1.user_id join valid_rsvp v2
on fs.user_b_id = v2.user_id 
and v1.event_id = v2.event_id
where fs.status = 'not_friends'
group by fs.user_a_id, fs.user_b_id
having COUNT(*) >=2 
order by fs.user_a_id, fs.user_b_id
--Câu 46: Airbnb SQL – Matching Rental Amenities
--C1: dùng selfjoin để tìm ra cặp có cùng số lượng so sánh tổng số amenity của 1 cặp với từng đối tượng trong cặp đó nếu bằng nhau hết => là 1 cặp cùng amenity
WITH common AS (
    SELECT
        l.listing_id,
        ml.listing_id AS matching_listing_id,
        COUNT(*) AS common_amenities
    FROM Listings l
    JOIN Listings ml
        ON l.amenity = ml.amenity
       AND l.listing_id <> ml.listing_id
    GROUP BY
        l.listing_id,
        ml.listing_id
),
total AS (
    SELECT
        listing_id,
        COUNT(*) AS total_amenities
    FROM Listings
    GROUP BY listing_id
)
SELECT
    c.listing_id,
    c.matching_listing_id
FROM common c
JOIN total t1
    ON c.listing_id = t1.listing_id
JOIN total t2
    ON c.matching_listing_id = t2.listing_id
WHERE c.common_amenities = t1.total_amenities
  AND c.common_amenities = t2.total_amenities;
--C2: dùng array_agg gộp các amenity thành 1 tập hợp sau đó join lại nhìn trực quan hơn
WITH listing_amenities AS (
    SELECT
        listing_id,
        ARRAY_AGG(amenity ORDER BY amenity) AS amenities
    FROM Listings
    GROUP BY listing_id
)
SELECT
    l1.listing_id,
    l2.listing_id AS matching_listing_id
FROM listing_amenities l1
JOIN listing_amenities l2
    ON l1.amenities = l2.amenities
   AND l1.listing_id <> l2.listing_id
ORDER BY
    l1.listing_id,
    l2.listing_id;
--Câu 47: 
with cte as ( select user_id,
        DATE_TRUNC('week',event_date) as week
from user_actions
group by user_id , DATE_TRUNC('week',event_date)
),
 cte2 as(
select user_id ,
 week ,
 lead(week) over(partition by user_id order by week) as next_week
 from cte)
 select week,
      ROUND(COUNT(case when next_week != week +INTERVAL '7 days' or next_week is null then 1 end)*1.0/COUNT(*),2) AS churn_rate
from cte2 
group by week
order by week
--Câu 48:
WITH exclusive_employees AS (
    SELECT e.employee_id
    FROM employees e
    JOIN consulting_engagements ce 
        ON e.engagement_id = ce.engagement_id
    GROUP BY e.employee_id
    HAVING COUNT(DISTINCT ce.client_name) = 1
)
SELECT 
    ce.client_name,
    COUNT(e.employee_id) AS total_staffed,
    COUNT(ee.employee_id) AS exclusive_staffed
FROM employees e
JOIN consulting_engagements ce 
    ON e.engagement_id = ce.engagement_id
LEFT JOIN exclusive_employees ee 
    ON e.employee_id = ee.employee_id
GROUP BY ce.client_name
ORDER BY ce.client_name ASC;
--Câu 49: Consecutive Days
WITH distinct_days AS (
    SELECT DISTINCT user_id, record_date
    FROM sf_events
),
 tbl_island_event as (
select user_id ,
       record_date - (ROW_NUMBER() over(partition by user_id order by record_date) ::int)as island_event
from distinct_days)
select distinct user_id 
from tbl_island_event
group by user_id , island_event
having COUNT(*)>2
--Câu 50: Best Selling Item
--C1:
with tbl_total_paid  as(select  
        EXTRACT(MONTH from invoicedate) as month,
        description,
        (quantity*unitprice) as total_paid
from online_retail
where   quantity > 0 and invoiceno NOT LIKE 'C%'

),  cte as (
select  month,
        description,
         SUM(total_paid) as total_paid from tbl_total_paid
        
group by month,description)

, cte_rnk as (
select month , description , total_paid,
ROW_NUMBER() over (partition by month order by total_paid desc) as rnk
from cte)
select month,description ,total_paid
from cte_rnk
where rnk = 1
--C2: gộp lại 1 tbl thôi
WITH monthly_sales AS (
    SELECT
        date_part('month', invoicedate) AS month,
        description,
        SUM(unitprice * quantity) AS total_paid,
        RANK() OVER (
            PARTITION BY date_part('month', invoicedate)
            ORDER BY SUM(unitprice * quantity) DESC
        ) AS rnk
    FROM online_retail
    WHERE quantity > 0
    GROUP BY date_part('month', invoicedate), description
)
SELECT
    month,
    description,
    total_paid
FROM monthly_sales
WHERE rnk = 1;
--Câu 51: Rank Variance Per Country
with total_cmt_december as (
  select country,
    SUM(number_of_comments) as total_december_cmt,
    DENSE_RANK() over( order by SUM(number_of_comments) desc) rnk_december
  from fb_comments_count fc join fb_active_users fu 
        on fc.user_id = fu.user_id
  where fc.created_at >='12-01-2019' and fc.created_at <'01-01-2020'
  group by country)
, 
total_cmt_jan as (
  select country,
        SUM(number_of_comments) as total_jan_cmt,
        DENSE_RANK() over( order by SUM(number_of_comments) desc) rnk_jan
  from fb_comments_count fc join fb_active_users fu 
      on fc.user_id = fu.user_id
  where fc.created_at >='01-01-2020' and fc.created_at <'02-01-2020'
  group by country)

select td.country
from total_cmt_december  td  join total_cmt_jan tj 
on td.country = tj.country
where td.rnk_december > tj.rnk_jan
--Câu 52: Monthly Percentage Difference
WITH tbl_monthly AS (
    SELECT
        TO_CHAR(created_at, 'YYYY-MM') AS month,
        SUM(value) AS total_monthly
    FROM sf_transactions
    GROUP BY TO_CHAR(created_at, 'YYYY-MM')
),

tbl_monthly_prev AS (
    SELECT
        month,
        total_monthly,
        LAG(total_monthly) OVER (ORDER BY month) AS prev_total_monthly
    FROM tbl_monthly
)

SELECT
    month,
    ROUND((total_monthly - prev_total_monthly) * 100.0 / prev_total_monthly, 2) AS revenue_diff_pct
FROM tbl_monthly_prev
ORDER BY month;
--Câu 58: Counting Instances in Text
with cte as (SELECT LOWER(word) as low_word
FROM google_file_store t,
     regexp_split_to_table(regexp_replace(t.contents, '[[:punct:]]', '', 'g'), E'\\s+') AS word)
     select low_word ,COUNT(*)
     from cte 
     where low_word in ('bull','bear')
     group by low_word
--Câu 59: New And Existing Users
with cte as (select Extract (month from time_id) as month,user_id,
MIN(EXTRACT (MONTH from time_id)) over(partition by user_id) as month_begin
from fact_events)
select month ,
COUNT(DISTINCT CASE WHEN month = month_begin then user_id end)*1.0/COUNT(distinct user_id) as share_new_users,
COUNT(DISTINCT CASE WHEN month > month_begin then user_id end)*1.0/COUNT(distinct user_id) as share_existing_users

from cte
group by month
--Câu 60: Most Popular Client For Calls
WITH call_ratios AS (
    SELECT
        user_id,
        client_id,
        AVG(
            CASE
                WHEN event_type IN (
                    'video call received',
                    'video call sent',
                    'voice call received',
                    'voice call sent'
                ) THEN 1.0
                ELSE 0.0
            END
        ) AS call_share
    FROM fact_events
    GROUP BY user_id, client_id
    HAVING AVG(
        CASE
            WHEN event_type IN (
                'video call received',
                'video call sent',
                'voice call received',
                'voice call sent'
            ) THEN 1.0
            ELSE 0.0
        END
    ) >= 0.5
)
SELECT
    client_id
FROM call_ratios
GROUP BY client_id
ORDER BY COUNT(DISTINCT user_id) DESC
LIMIT 1;
--Câu 61: Find The Most Profitable Location
WITH signup_durations AS (
    SELECT
        signup_id,
        location,
        (signup_stop_date::DATE - signup_start_date::DATE) AS duration_days
    FROM signups
    WHERE signup_stop_date IS NOT NULL
),
avg_duration_by_loc AS (
    SELECT
        location,
        AVG(duration_days) AS avg_days
    FROM signup_durations
    GROUP BY location
),
avg_amt_by_loc AS (
    SELECT
        s.location,
        AVG(t.amt) AS avg_amt
    FROM signups s
    JOIN transactions t ON s.signup_id = t.signup_id
    GROUP BY s.location
)
SELECT
    d.location,
    d.avg_days,
    a.avg_amt,
    a.avg_amt / NULLIF(d.avg_days, 0) AS ratio
FROM avg_duration_by_loc d
JOIN avg_amt_by_loc a ON d.location = a.location
ORDER BY ratio DESC;
--Câu 62: Delivering and Placing Orders
WITH restaurant_metrics AS (
    SELECT
        restaurant_id,
        AVG(order_total) AS avg_order_total,
        AVG(
            EXTRACT(
                EPOCH FROM (placed_order_with_restaurant_datetime - customer_placed_order_datetime)
            )
        ) AS avg_time_diff_sec
    FROM doordash_delivery
    WHERE placed_order_with_restaurant_datetime IS NOT NULL
      AND customer_placed_order_datetime IS NOT NULL
      AND order_total IS NOT NULL
    GROUP BY restaurant_id
)
SELECT
    CORR(avg_order_total, avg_time_diff_sec) AS correlation
FROM restaurant_metrics;
--Câu 63: Lowest Revenue Generated Restaurants
WITH restaurant_revenue AS (
    SELECT
        restaurant_id,
        SUM(order_total) AS total_revenue,
        NTILE(50) OVER (ORDER BY SUM(order_total) ASC) AS revenue_bucket
    FROM delivery_details 
    WHERE customer_placed_order_datetime >= '2020-05-01'
      AND customer_placed_order_datetime < '2020-06-01'
    GROUP BY restaurant_id
)
SELECT
    restaurant_id,
    total_revenue
FROM restaurant_revenue
WHERE revenue_bucket = 1
ORDER BY total_revenue DESC
--Câu 64: Most Senior & Junior Employee
WITH ranked_employees AS (
    SELECT
        first_name,
        last_name,
        hire_date,
        termination_date,
        COALESCE(termination_date::date, CURRENT_DATE) - hire_date::date AS tenure_days,
        RANK() OVER (ORDER BY hire_date ASC) AS asc_hire_rank,
        RANK() OVER (ORDER BY hire_date DESC) AS desc_hire_rank
    FROM uber_employees
)
SELECT
    CASE
        WHEN asc_hire_rank = 1 AND desc_hire_rank = 1 THEN 'Both'
        WHEN asc_hire_rank = 1 THEN 'Most Senior'
        WHEN desc_hire_rank = 1 THEN 'Most Junior'
    END AS employee_type,
    first_name,
    last_name,
    hire_date,
    termination_date,
    tenure_days
FROM ranked_employees
WHERE asc_hire_rank = 1
   OR desc_hire_rank = 1
--Câu 65: Maximum Number of Employees Reached
WITH daily_changes AS (
   
    SELECT 
        hire_date::date AS event_date, 
        1 AS delta
    FROM uber_employees
    WHERE hire_date IS NOT NULL

    UNION ALL

    SELECT 
        termination_date::date AS event_date, 
        -1 AS delta
    FROM uber_employees
    WHERE termination_date IS NOT NULL
),
daily_headcount AS (
   
    SELECT
        event_date,
        SUM(SUM(delta)) OVER (ORDER BY event_date ASC) AS active_employees
    FROM daily_changes
    GROUP BY event_date
),
employee_timeline AS (

    SELECT
        e.id,
        d.event_date,
        d.active_employees,
        ROW_NUMBER() OVER (
            PARTITION BY e.id 
            ORDER BY d.active_employees DESC, d.event_date ASC
        ) AS rn
    FROM uber_employees AS e
    JOIN daily_headcount AS d
        ON d.event_date >= e.hire_date::date
       AND d.event_date < COALESCE(e.termination_date::date, CURRENT_DATE)
)
SELECT
    id,
    active_employees AS max_employees,
    event_date AS first_date_reached
FROM employee_timeline
WHERE rn = 1
ORDER BY id;
--Câu 66: Retention Rate
with max_activity as (select user_id, MAX(record_date) as max_date
from sf_events
group by user_id)
, dec_2020 as(
select distinct account_id ,
user_id
from sf_events 
WHERE record_date >= '2020-12-01'
      AND record_date < '2021-01-01'
),
jan_2021 as (SELECT DISTINCT
        account_id,
        user_id
    FROM sf_events
    WHERE record_date >= '2021-01-01'
      AND record_date < '2021-02-01')
      , 
dec_retention AS (
    SELECT
        d.account_id,
        COUNT(CASE WHEN m.max_date >= '2021-01-01' THEN 1 END)::NUMERIC
            / NULLIF(COUNT(*), 0) AS ret_dec
    FROM dec_2020 d
    JOIN max_activity m ON d.user_id = m.user_id
    GROUP BY d.account_id
),
jan_retention AS (
    SELECT
        j.account_id,
        COUNT(CASE WHEN m.max_date >= '2021-02-01' THEN 1 END)::NUMERIC
            / NULLIF(COUNT(*), 0) AS ret_jan
    FROM jan_2021 j
    JOIN max_activity m ON j.user_id = m.user_id
    GROUP BY j.account_id
),
all_accounts AS (
    SELECT account_id FROM dec_2020
    UNION
    SELECT account_id FROM jan_2021
)
SELECT
    a.account_id,
    COALESCE(j.ret_jan / NULLIF(d.ret_dec, 0), 0) AS retention_ratio
FROM all_accounts a
LEFT JOIN dec_retention d ON a.account_id = d.account_id
LEFT JOIN jan_retention j ON a.account_id = j.account_id
ORDER BY a.account_id
--Câu 67: Revenue Over Time
with cte as (select  LEFT(created_at::text,7) as time_purchase,SUM(purchase_amt) total_amt_month from amazon_purchases
where purchase_amt > 0
group by time_purchase)
select time_purchase,
AVG(total_amt_month) over(order by time_purchase ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) as rolling_3rd_month
from cte
--Câu 68: Player with Longest Streak
with gap_lose as (select player_id,match_date,match_result,
SUM(CASE WHEN match_result='L' then 1 else 0 end ) over(partition by player_id order by match_date) as sum_lose
from players_results)
, grp_island_w_streak as (
select player_id , 
sum_lose,
COUNT(*) as win_streak,
DENSE_RANK() over(order by COUNT(*) desc) as rnk
from gap_lose
where match_result = 'W'
group by player_id , sum_lose
)
select player_id , win_streak from grp_island_w_streak
where rnk = 1
--Câu 69: Actor Rating Difference Analysis
with cte as (select *, 
RANK() over(partition by actor_name order by release_date desc) as rnk_date 
from actor_rating_shift)
,cte2 as (select actor_name , AVG(film_rating) as lastest_rating from cte where rnk_date=1 group by actor_name)
,cte3 as (select actor_name , avg(film_rating) avg_rating from cte where rnk_date !=1 group by actor_name)
select cte2.actor_name,
cte2.lastest_rating ,
cte3.avg_rating,
cte2.lastest_rating - cte3.avg_rating as rating_difference
from cte2 join cte3 on cte2.actor_name = cte3.actor_name

