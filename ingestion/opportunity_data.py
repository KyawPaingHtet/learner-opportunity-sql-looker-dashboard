import pandas as pd
from sqlalchemy import create_engine

# 1. File Path 
file_path = r'D:\Raw sources\#Opportunity Data.csv'  
df = pd.read_csv(file_path) 

# 2. Database Connection (pass here mean hidden password)
engine = create_engine('postgresql+psycopg2://postgres:pass@localhost:5432/excelerate_db')

# 3. Direct Upload to PostgreSQL
df.to_sql('opportunity_data', engine, if_exists='replace', index=False)

print("Importing data to opportunity_data Table is successful.")