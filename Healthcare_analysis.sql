--Total appointments
select
 Count(*) AS Total_appointments
 From `medical_appointments.Analysis`


--Count of patients in each status

SELECT
status,
count(*) AS appointment_count,
From `medical_appointments.Analysis`
WHERE status IS NOT NULL
GROUP BY status

--The Combined dataset called "Analysis"
Select
  p.*EXCEPT(email),
  A.*EXCEPT(doctor_id,patient_id),
  d.*EXCEPT(phone_number,email),
  b.*EXCEPT(patient_id,treatment_id),
  t.*EXCEPT(appointment_id,description)
from decoded-tribute-506013-j4.medical_appointments.patients AS p

left join
decoded-tribute-506013-j4.medical_appointments.appointments as A
ON p.patient_id = A.patient_id

LEFT JOIN
decoded-tribute-506013-j4.medical_appointments.billings as b
ON p.patient_id=b.patient_id

left join
decoded-tribute-506013-j4.medical_appointments.Doctors as d
ON a.doctor_id=d.doctor_id

left join
decoded-tribute-506013-j4.medical_appointments.treatments as t
ON A.appointment_id=t.appointment_id

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY p.patient_id
    ORDER BY a.appointment_date DESC
) = 1

-- The No-show rate
SELECT
    COUNTIF(Status = 'No-show') AS Missed_Appointments,

    COUNTIF(Status = 'Completed') AS Attended_Appointments,

    COUNTIF(Status IN ('No-show', 'Completed'))
        AS Total_Resolved_Appointments,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(Status = 'No-show'),
            COUNTIF(Status IN ('No-show', 'Completed'))
        ) * 100,
        2
    ) AS No_Show_Rate

FROM `medical_appointments.Analysis`;

--Gender effect on the No-show rate
SELECT
   Gender,
  COUNTIF(Status IN ('No-show', 'Completed'))
        AS Total_Resolved_Appointments,
  COUNTIF(Status = 'No-show') As Missed_appointments,
   ROUND(
        SAFE_DIVIDE(
            COUNTIF(Status = 'No-show'),
            COUNTIF(Status IN ('No-show', 'Completed'))
        ) * 100,
        2
    ) AS No_Show_Rate,
FROM `medical_appointments.Analysis`
GROUP BY gender

--The age effect on the No-show rate
SELECT
  CASE
    WHEN DATE_DIFF(CURRENT_DATE(), date_of_birth, YEAR) BETWEEN 0 AND 17
      THEN '0-17'
    WHEN DATE_DIFF(CURRENT_DATE(), date_of_birth, YEAR) BETWEEN 18 AND 30
      THEN '18-30'
    WHEN DATE_DIFF(CURRENT_DATE(), date_of_birth, YEAR) BETWEEN 31 AND 45
      THEN '31-45'
    WHEN DATE_DIFF(CURRENT_DATE(), date_of_birth, YEAR) BETWEEN 46 AND 60
      THEN '46-60'
    WHEN DATE_DIFF(CURRENT_DATE(), date_of_birth, YEAR) > 60 THEN '60+'
    END
    AS Age_Group,
  COUNTIF(status IN ('No-show', 'Completed')) AS Total_Resolved_Appointments,
  COUNTIF(status = 'No-show') AS Missed_appointments,
  ROUND(
    SAFE_DIVIDE(
      COUNTIF(status = 'No-show'), COUNTIF(status IN ('No-show', 'Completed')))
      * 100,
    2)
    AS No_Show_Rate
FROM `medical_appointments.Analysis`
WHERE date_of_birth IS NOT NULL
GROUP BY Age_Group
ORDER BY No_Show_Rate DESC;

--The Address effect on the No-Show rate

SELECT
    address,

    COUNT(*) AS Total_Appointments,

    COUNTIF(Status = 'No-show') AS Missed_Appointments,

    COUNTIF(Status = 'Completed') AS Attended_Appointments,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(Status = 'No-show'),
            COUNTIF(Status IN ('No-show', 'Completed'))
        ) * 100,
        2
    ) AS No_Show_Rate

FROM medical_appointments.Analysis

GROUP BY address

HAVING COUNTIF(Status IN ('No-show', 'Completed')) > 0

ORDER BY No_Show_Rate DESC

--The effect of the payment status on the No-show rate

SELECT
  Payment_Status,

  COUNT(*) AS Total_Appointments,

  COUNTIF(Status = 'No-show') AS No_Show_Count,

  COUNTIF(Status = 'Completed') AS Completed_Count,

  ROUND(
    SAFE_DIVIDE(
      COUNTIF(Status = 'No-show'),
      COUNTIF(Status IN ('No-show', 'Completed'))
    ) * 100,
    2
  ) AS No_Show_Rate

FROM `medical_appointments.Analysis`

Where payment_status IS NOT NULL

GROUP BY Payment_Status

ORDER BY No_Show_Rate DESC;

--The effect of costs on the Noshow-rate
WITH Cost_Groups AS (
  SELECT
    Status,
    Cost,
    NTILE(4) OVER (ORDER BY Cost) AS Cost_Quartile

  FROM medical_appointments.Analysis

  WHERE Cost IS NOT NULL
    AND Status IN ('No-show', 'Completed')
)

SELECT
  CASE
    WHEN Cost_Quartile = 1 THEN 'Q1 - Lowest Cost'
    WHEN Cost_Quartile = 2 THEN 'Q2 - Low-Medium Cost'
    WHEN Cost_Quartile = 3 THEN 'Q3 - Medium-High Cost'
    WHEN Cost_Quartile = 4 THEN 'Q4 - Highest Cost'
  END AS Cost_Group,

  COUNT(*) AS Total_Appointments,

  COUNTIF(Status = 'No-show') AS No_Show_Count,

  COUNTIF(Status = 'Completed') AS Completed_Count,

  ROUND(
    SAFE_DIVIDE(
      COUNTIF(Status = 'No-show'),
      COUNT(*)
    ) * 100,
    2
  ) AS No_Show_Rate,

  ROUND(AVG(Cost), 2) AS Average_Cost

FROM Cost_Groups

GROUP BY Cost_Quartile, Cost_Group

ORDER BY Cost_Quartile;

-- the cost status effect on the No-show rate

WITH Cost_Groups AS (
  SELECT
    Payment_Status,
    Status,
    Cost,

    NTILE(4) OVER (ORDER BY Cost) AS Cost_Quartile

  FROM medical_appointments.Analysis

  WHERE Payment_Status IS NOT NULL
    AND Cost IS NOT NULL
    AND Status IN ('No-show', 'Completed')
)

SELECT
  Payment_Status,

  CASE
    WHEN Cost_Quartile = 1 THEN 'Q1 - Lowest Cost'
    WHEN Cost_Quartile = 2 THEN 'Q2 - Low-Medium Cost'
    WHEN Cost_Quartile = 3 THEN 'Q3 - Medium-High Cost'
    WHEN Cost_Quartile = 4 THEN 'Q4 - Highest Cost'
  END AS Cost_Group,

  COUNT(*) AS Total_Appointments,

  COUNTIF(Status = 'No-show') AS No_Show_Count,

  COUNTIF(Status = 'Completed') AS Completed_Count,

  ROUND(
    SAFE_DIVIDE(
      COUNTIF(Status = 'No-show'),
      COUNT(*)
    ) * 100,
    2
  ) AS No_Show_Rate

FROM Cost_Groups

GROUP BY Payment_Status, Cost_Group

ORDER BY Payment_Status, Cost_Group;

--The reason of visit effect on the No-show rate

SELECT
  Reason_for_Visit,

  COUNT(*) AS Total_Resolved_Appointments,

  COUNTIF(Status = 'No-show') AS No_Show_Count,

  COUNTIF(Status = 'Completed') AS Completed_Count,

  ROUND(
    SAFE_DIVIDE(
      COUNTIF(Status = 'No-show'),
      COUNTIF(Status IN ('No-show', 'Completed'))
    ) * 100,
    2
  ) AS No_Show_Rate

FROM `medical_appointments.Analysis`

WHERE Reason_for_Visit IS NOT NULL
  AND Status IN ('No-show', 'Completed')

GROUP BY Reason_for_Visit

ORDER BY No_Show_Rate DESC;

The effect of Doctors on the No-show rate

SELECT
  first_name_1,

  COUNTIF(Status IN ('No-show', 'Completed')) AS Total_Resolved_Appointments,

  COUNTIF(Status = 'No-show') AS No_Show_Count,

  COUNTIF(Status = 'Completed') AS Completed_Count,

  ROUND(
    SAFE_DIVIDE(
      COUNTIF(Status = 'No-show'),
      COUNTIF(Status IN ('No-show', 'Completed'))
    ) * 100,
    2
  ) AS No_Show_Rate

FROM medical_appointments.Analysis

WHERE first_name_1 IS NOT NULL
  AND Status IN ('No-show', 'Completed')

GROUP BY first_name_1

ORDER BY No_Show_Rate DESC; 




