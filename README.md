# HealthCare_appointment_analysis
Dataset Source

This project uses the Hospital Management Dataset published by kanakbaghel on Kaggle.

- Dataset: Hospital Management Dataset
- Creator/uploader: kanakbaghel
- Source: https://www.kaggle.com/datasets/kanakbaghel/hospital-management-dataset
- License: CC BY-SA 4.0

The dataset is designed to simulate a hospital management system.

Data Cleaning

The original dataset contained 50 appointment records. Two rows identified as dirty data were removed during data preparation, leaving 48 records for analysis.

The cleaned dataset contains:

Appointment Status| Count
Scheduled| 15
Cancelled| 15
Completed| 13
No-show| 5
Total| 48

Key Finding

The no-show rate among resolved appointments was 27.78%, calculated as:

"5 No-show / (5 No-show + 13 Completed)"

Scheduled and Cancelled appointments were excluded from this calculation because their attendance outcome was not recorded as Completed or No-show.

Limitations

The dataset is simulated and contains only 48 records after cleaning. Therefore, the findings are limited to the data analyzed and should not be generalized to real-world healthcare settings or patient populations.

The analysis identifies patterns within this dataset but does not establish causal relationships. Further investigation would require a larger, more representative dataset and additional relevant variables.

Attribution and License

Dataset: Hospital Management Dataset
Creator/uploader: kanakbaghel
Source: https://www.kaggle.com/datasets/kanakbaghel/hospital-management-dataset
License: CC BY-SA 4.0

The dataset is attributed to its creator. Please refer to the dataset page for the license terms, especially if redistributing modified versions of the dataset.
![Power BI Dashboard](Dashboard.png)
