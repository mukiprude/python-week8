# Step 1: Import libraries
import pandas as pd

# Step 2: Load the data
df = pd.read_csv("metadata.csv")

# Step 3: Inspect first few rows
print(df.head())

# Step 4: Check dimensions
print("Shape:", df.shape)   # (rows, columns)

# Step 5: Data types
print(df.dtypes)

# Step 6: Missing values
print(df.isnull().sum())

# Step 7: Summary statistics
print(df.describe())
# Handle missing values
# Drop columns with too many missing values
df_clean = df.dropna(axis=1, thresh=len(df)*0.3)  # keep columns with at least 30% data

# Fill missing abstracts with empty string
df_clean['abstract'] = df_clean['abstract'].fillna("")

# Convert publish_time to datetime
df_clean['publish_time'] = pd.to_datetime(df_clean['publish_time'], errors='coerce')

# Extract year
df_clean['year'] = df_clean['publish_time'].dt.year

# Add abstract word count
df_clean['abstract_word_count'] = df_clean['abstract'].apply(lambda x: len(str(x).split()))
import matplotlib.pyplot as plt
from wordcloud import WordCloud

# 1. Count papers by year
year_counts = df_clean['year'].value_counts().sort_index()
plt.bar(year_counts.index, year_counts.values)
plt.title("Publications by Year")
plt.xlabel("Year")
plt.ylabel("Number of Papers")
plt.show()

# 2. Top journals
top_journals = df_clean['journal'].value_counts().head(10)
top_journals.plot(kind='bar')
plt.title("Top Journals Publishing COVID-19 Research")
plt.xlabel("Journal")
plt.ylabel("Count")
plt.show()

# 3. Word cloud from titles
titles = " ".join(df_clean['title'].dropna())
wordcloud = WordCloud(width=800, height=400, background_color="white").generate(titles)
plt.imshow(wordcloud, interpolation='bilinear')
plt.axis("off")
plt.title("Most Frequent Words in Titles")
plt.show()

# 4. Distribution of paper counts by source
df_clean['source_x'].value_counts().head(10).plot(kind='bar')
plt.title("Paper Counts by Source")
plt.show()
import streamlit as st
import pandas as pd
import matplotlib.pyplot as plt
from wordcloud import WordCloud

# Load data
df = pd.read_csv("metadata.csv")
df['publish_time'] = pd.to_datetime(df['publish_time'], errors='coerce')
df['year'] = df['publish_time'].dt.year

st.title("CORD-19 Data Explorer")
st.write("Simple exploration of COVID-19 research papers")

# Interactive widget
year_range = st.slider("Select year range", 2019, 2022, (2020, 2021))
filtered = df[(df['year'] >= year_range[0]) & (df['year'] <= year_range[1])]

# Publications over time
year_counts = filtered['year'].value_counts().sort_index()
fig, ax = plt.subplots()
ax.bar(year_counts.index, year_counts.values)
st.pyplot(fig)

# Sample data
st.write("Sample Data")
st.write(filtered.head())
