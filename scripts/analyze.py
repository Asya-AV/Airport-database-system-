import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from scipy import stats
from sqlalchemy import create_engine

# Подключение к PostgreSQL
engine = create_engine('postgresql://postgres:@localhost:5432/postgres')

# 1. Извлечение данных из БД
tickets = pd.read_sql("SELECT * FROM airport.ticket", engine)
planes = pd.read_sql("SELECT * FROM airport.plane", engine)
salary_hist = pd.read_sql("SELECT * FROM airport.pilotsalaryhistory", engine)

# 2. Построение графиков

## A. Распределение цен на билеты
plt.figure(figsize=(10, 6))
sns.histplot(tickets['price'], bins=30, kde=True)
plt.title('Распределение цен на билеты')
plt.xlabel('Цена')
plt.ylabel('Количество')
plt.grid()
plt.show()

## B. Boxplot цен
plt.figure(figsize=(6, 4))
sns.boxplot(x=tickets['price'])
plt.title('Boxplot цен на билеты')
plt.show()

## C. Динамика зарплат пилота ID=1
salary_hist['history_dttm'] = pd.to_datetime(salary_hist['history_dttm'])
pilot1 = salary_hist[salary_hist['pilot_id'] == 1].sort_values('history_dttm')

plt.figure(figsize=(8, 5))
plt.plot(pilot1['history_dttm'], pilot1['salary'], marker='o')
plt.title('Изменение зарплаты пилота ID=1')
plt.xlabel('Дата')
plt.ylabel('Зарплата')
plt.grid()
plt.show()

# 3. Проверка гипотез

## Гипотеза 1: средняя цена билета > 6000
mean_price = tickets['price'].mean()
t_stat, p_value = stats.ttest_1samp(tickets['price'], 6000)
print(f"Средняя цена: {mean_price:.2f}")
print("p-value:", p_value)
if p_value < 0.05 and mean_price > 6000:
    print("Гипотеза подтверждена: цена выше 6000")
else:
    print("Гипотеза не подтверждена")

## Гипотеза 2: нормальность распределения цен 
shapiro_stat, shapiro_p = stats.shapiro(tickets['price'].sample(500))
print("Shapiro p-value:", shapiro_p)
if shapiro_p < 0.05:
    print("Гипотеза подтверждена: распределение цен — не нормальное")
else:
    print("Распределение цен может быть нормальным")

## Гипотеза 3: Увеличиваются ли зарплаты у пилота ID=1
corr = pilot1['salary'].corr(pilot1['history_dttm'].astype(int))
print(f"Корреляция между датой и зарплатой: {corr:.2f}")
if corr > 0.5:
    print("Гипотеза подтверждена: зарплата растёт со временем")
else:
    print("Тенденции роста нет или слабая")