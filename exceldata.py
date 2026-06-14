import mysql.connector
import pandas as pd

conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="123456",
    database="interview_platform"
)

query = "SELECT * FROM users"

df = pd.read_sql(query, conn)

df.to_excel("users_data.xlsx", index=False)

print("Excel file created successfully!")