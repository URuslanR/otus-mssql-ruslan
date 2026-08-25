/*
Домашнее задание по курсу MS SQL Server Developer в OTUS.
Занятие "02 - Оператор SELECT и простые фильтры, JOIN".

Задания выполняются с использованием базы данных WideWorldImporters.

Бэкап БД WideWorldImporters можно скачать отсюда:
https://github.com/Microsoft/sql-server-samples/releases/download/wide-world-importers-v1.0/WideWorldImporters-Full.bak

Описание WideWorldImporters от Microsoft:
* https://docs.microsoft.com/ru-ru/sql/samples/wide-world-importers-what-is
* https://docs.microsoft.com/ru-ru/sql/samples/wide-world-importers-oltp-database-catalog
*/

-- ---------------------------------------------------------------------------
-- Задание - написать выборки для получения указанных ниже данных.
-- ---------------------------------------------------------------------------

USE WideWorldImporters

/*
1. Все товары, в названии которых есть "urgent" или название начинается с "Animal".
Вывести: ИД товара (StockItemID), наименование товара (StockItemName).
Таблицы: Warehouse.StockItems.
*/

SELECT *
  FROM [WideWorldImporters].[Warehouse].[StockItems]
  WHERE StockItemName like '%urgent%' 
	or StockItemName like 'Animal%'

/*
2. Поставщиков (Suppliers), у которых не было сделано ни одного заказа (PurchaseOrders).
Сделать через JOIN, с подзапросом задание принято не будет.
Вывести: ИД поставщика (SupplierID), наименование поставщика (SupplierName).
Таблицы: Purchasing.Suppliers, Purchasing.PurchaseOrders.
По каким колонкам делать JOIN подумайте самостоятельно.
*/

SELECT s.SupplierID, s.SupplierName
  FROM [WideWorldImporters].[Purchasing].[Suppliers] s
	left join [WideWorldImporters].[Purchasing].[PurchaseOrders] p ON p.SupplierID =s.SupplierID
  WHERE p.SupplierID is null

/*
3. Заказы (Orders) с ценой товара (UnitPrice) более 100$ 
либо количеством единиц (Quantity) товара более 20 штук
и присутствующей датой комплектации всего заказа (PickingCompletedWhen).
Вывести:
* OrderID
* дату заказа (OrderDate) в формате ДД.ММ.ГГГГ
* название месяца, в котором был сделан заказ
* номер квартала, в котором был сделан заказ
* треть года, к которой относится дата заказа (каждая треть по 4 месяца)
* имя заказчика (Customer)
Добавьте вариант этого запроса с постраничной выборкой,
пропустив первую 1000 и отобразив следующие 100 записей.

Сортировка должна быть по номеру квартала, трети года, дате заказа (везде по возрастанию).

Таблицы: Sales.Orders, Sales.OrderLines, Sales.Customers.
*/

-- не знаю как вывести треть года.

SELECT o.OrderID, CONVERT(varchar, o.OrderDate, 104) as [ДатаЗаказа],  FORMAT(o.OrderDate, 'MMMM', 'ru-ru') as [Месяц], DATEPART(QUARTER, o.OrderDate) as [НомерКвартала], 
	[ТретьГода] = CASE 
		WHEN MONTH(o.OrderDate) in (1, 2, 3, 4) THEN 1
		WHEN MONTH(o.OrderDate) in (5, 6, 7, 8) THEN 2
		ELSE 3
		END,
		c.CustomerName
FROM [WideWorldImporters].[Sales].[Orders] o
	join [WideWorldImporters].[Sales].[OrderLines] ol ON ol.OrderID = o.OrderID
	join Sales.Customers c on c.CustomerID = o.CustomerID
WHERE ol.UnitPrice > 100 or (ol.Quantity > 20 and ol.PickingCompletedWhen is not null)
ORDER BY НомерКвартала, ДатаЗаказа, ТретьГода
OFFSET 1000 rows				-- пропустить 0 строк
FETCH NEXT 100 rows ONLY


/*
4. Заказы поставщикам (Purchasing.Suppliers),
которые должны быть исполнены (ExpectedDeliveryDate) в январе 2013 года
с доставкой "Air Freight" или "Refrigerated Air Freight" (DeliveryMethodName)
и которые исполнены (IsOrderFinalized).
Вывести:
* способ доставки (DeliveryMethodName)
* дата доставки (ExpectedDeliveryDate)
* имя поставщика
* имя контактного лица принимавшего заказ (ContactPerson)

Таблицы: Purchasing.Suppliers, Purchasing.PurchaseOrders, Application.DeliveryMethods, Application.People.
*/

SELECT ad.DeliveryMethodName, pp.ExpectedDeliveryDate, ps.SupplierName, ap.FullName
FROM Purchasing.Suppliers ps
	join Purchasing.PurchaseOrders pp on pp.SupplierID = ps.SupplierID
	join Application.DeliveryMethods ad on ad.DeliveryMethodID = ps.DeliveryMethodID
	join Application.People ap on ap.PersonID = pp.ContactPersonID
WHERE YEAR(pp.ExpectedDeliveryDate) = 2013 and MONTH(pp.ExpectedDeliveryDate) = 1
		and (ad.DeliveryMethodName = 'Air Freight' or ad.DeliveryMethodName = 'Refrigerated Air Freight')
		and pp.IsOrderFinalized = 1

/*
5. Десять последних продаж (по дате продажи) с именем клиента и именем сотрудника,
который оформил заказ (SalespersonPerson).
Сделать без подзапросов.
*/

SELECT TOP 10 O.OrderID, p.FullName, c.CustomerName
FROM Sales.Orders o
	join Sales.Customers c on c.CustomerID = o.CustomerID
	join Application.People p on p.PersonID = c.PrimaryContactPersonID
ORDER BY ExpectedDeliveryDate desc

/*
6. Все ид и имена клиентов и их контактные телефоны,
которые покупали товар "Chocolate frogs 250g".
Имя товара смотреть в таблице Warehouse.StockItems.
*/

SELECT c.CustomerID, c.CustomerName, c.PhoneNumber, s.StockItemName
FROM Sales.Customers c
	join Sales.Orders o on o.CustomerID = c.CustomerID
	join Sales.OrderLines ol on ol.OrderID = o.OrderID
	join Warehouse.StockItems s on s.StockItemID = ol.StockItemID
WHERE s.StockItemName = 'Chocolate frogs 250g'
