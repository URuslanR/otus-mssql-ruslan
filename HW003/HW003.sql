/*
Домашнее задание по курсу MS SQL Server Developer в OTUS.
Занятие "02 - Оператор SELECT и простые фильтры, GROUP BY, HAVING".

Задания выполняются с использованием базы данных WideWorldImporters.

Бэкап БД можно скачать отсюда:
https://github.com/Microsoft/sql-server-samples/releases/tag/wide-world-importers-v1.0
Нужен WideWorldImporters-Full.bak

Описание WideWorldImporters от Microsoft:
* https://docs.microsoft.com/ru-ru/sql/samples/wide-world-importers-what-is
* https://docs.microsoft.com/ru-ru/sql/samples/wide-world-importers-oltp-database-catalog
*/

-- ---------------------------------------------------------------------------
-- Задание - написать выборки для получения указанных ниже данных.
-- ---------------------------------------------------------------------------

USE WideWorldImporters

/*
1. Посчитать среднюю цену товара, общую сумму продажи по месяцам.
Вывести:
* Год продажи (например, 2015)
* Месяц продажи (например, 4)
* Средняя цена за месяц по всем товарам
* Общая сумма продаж за месяц

Продажи смотреть в таблице Sales.Invoices и связанных таблицах.
*/

SELECT YEAR(ConfirmedDeliveryTime) AS Год, MONTH(ConfirmedDeliveryTime) as Месяц, AVG(il.UnitPrice), SUM(il.ExtendedPrice)
FROM Sales.Invoices i
	join Sales.InvoiceLines il on il.InvoiceID = i.InvoiceID
GROUP BY YEAR(ConfirmedDeliveryTime), MONTH(ConfirmedDeliveryTime)
ORDER BY 1, 2

SELECT YEAR(ConfirmedDeliveryTime) AS Год, MONTH(ConfirmedDeliveryTime) as Месяц,
	* 
FROM Sales.Invoices i
	join Sales.InvoiceLines il on il.InvoiceID = i.InvoiceID
GROUP BY 1, 2

SELECT TOP 10 Quantity, UnitPrice, UnitPrice * Quantity, UnitPrice * Quantity + TaxAmount, * 
FROM Sales.InvoiceLines

/*
2. Отобразить все месяцы, где общая сумма продаж превысила 4 600 000

Вывести:
* Год продажи (например, 2015)
* Месяц продажи (например, 4)
* Общая сумма продаж

Продажи смотреть в таблице Sales.Invoices и связанных таблицах.
*/

SELECT YEAR(ConfirmedDeliveryTime) AS Год, MONTH(ConfirmedDeliveryTime) as Месяц, SUM(il.ExtendedPrice) as СуммаПродаж
FROM Sales.Invoices i
	join Sales.InvoiceLines il on il.InvoiceID = i.InvoiceID
GROUP BY YEAR(ConfirmedDeliveryTime), MONTH(ConfirmedDeliveryTime)
HAVING SUM(il.ExtendedPrice) > 4600000


/*
3. Вывести сумму продаж, дату первой продажи
и количество проданного по месяцам, по товарам,
продажи которых менее 50 ед в месяц.
Группировка должна быть по году,  месяцу, товару.

Вывести:
* Год продажи
* Месяц продажи
* Наименование товара
* Сумма продаж
* Дата первой продажи
* Количество проданного

Продажи смотреть в таблице Sales.Invoices и связанных таблицах.
*/

SELECT YEAR(ConfirmedDeliveryTime) AS Год, MONTH(ConfirmedDeliveryTime) as Месяц, si.StockItemName, SUM(il.ExtendedPrice) as СуммаПродаж, min(ConfirmedDeliveryTime) as ДатаПервойПродажи, sum(il.Quantity) as КоличествоПроданого
FROM Sales.Invoices i
	join Sales.InvoiceLines il on il.InvoiceID = i.InvoiceID
	join Warehouse.StockItems si on si.StockItemID = il.StockItemID
--WHERE ConfirmedDeliveryTime IS NOT NULL
GROUP BY YEAR(ConfirmedDeliveryTime), MONTH(ConfirmedDeliveryTime), si.StockItemName
HAVING SUM(il.Quantity) > 50
ORDER BY 1, 2, 3

-- ---------------------------------------------------------------------------
-- Опционально
-- ---------------------------------------------------------------------------
/*
Написать запросы 2-3 так, чтобы если в каком-то месяце не было продаж,
то этот месяц также отображался бы в результатах, но там были нули.
*/
