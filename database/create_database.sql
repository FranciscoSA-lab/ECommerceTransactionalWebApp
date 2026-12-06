-- 1. Create Database (idempotent)
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'ECommerceDB')
BEGIN
    CREATE DATABASE ECommerceDB;
END;
GO

USE ECommerceDB;
GO
