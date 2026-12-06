Instituto Tecnológico de Costa Rica

Proyecto 3 – Bases de Datos II

**Profesor:** Cristian Paz Campos Agüero

**Estudiantes:**
- Elian J. Trejos Quirós - 2024143262
- Owen Smith Cerdas - 2024083328

II semestre, 2026

---

# Solución de Inteligencia de Negocios - BikeStores

## Introducción

Solución de BI sobre la base de ejemplo **BikeStores**, hecha completamente con productos Microsoft: ETL en SSIS, Data Warehouse en SQL Server, job en el Agente SQL Server, cubo en Analysis Services y dashboards en Power BI.

## Objetivos alcanzados

| Requisito | Implementación |
| --- | --- |
| ETL | Paquetes SSIS que copian las 9 tablas de BikeStores a `BikeStoresStage` y cargan dimensiones y hechos en `BikeStoresDW`. |
| Orquestador y job | `Orquestador.dtsx` ejecuta Extract, Dimensiones y Hechos en orden. Publicado en el catálogo SSISDB y ejecutado a diario a las 02:00 por el job `ETL BikeStores`. |
| Data Warehouse | Dimensiones Product, Store, Order (SCD1), Customer y Staff (SCD2) y Date con granularidad diaria. Hechos `FactSales` (cantidad, total, descuento y fechas de orden, requerida y envío) y `FactInventory`. Clientes y empleados con nombre completo "nombre apellidos". |
| Cubo | Proyecto SSAS multidimensional `BikeStoresCubo` publicado en el servidor. |
| Dashboard de Ventas | Total vendido por mes, y total vendido y cantidad por sucursal, categoría, empleado, producto y cliente. Filtros por Cliente, Marca y rango de fechas. Consulta el DW. |
| Dashboard de Inventario | Total de inventario por categoría, marca y sucursal. Filtros por Sucursal y Categoría. Consulta el DW. |

## Objetivos no alcanzados

Ninguno.

## Requisitos

- SQL Server 2022 (Database Engine, Integration Services y Analysis Services multidimensional) con SSMS.
- Visual Studio 2022 con las extensiones de SSIS y Analysis Services.
- Power BI Desktop.
- Base BikeStores ([scripts oficiales](https://www.sqlservertutorial.net/getting-started/sql-server-sample-database/)).

## Instalación

1. Crear las bases `BikeStores`, `BikeStoresStage` y `BikeStoresDW`, y cargar BikeStores con sus scripts oficiales.
2. Ejecutar `Scripts/CrearDW.sql` para crear las tablas del DW y llenar DimDate.
3. Abrir `BikeStoresETL/BikeStoresETL.sln` y ejecutar `Orquestador.dtsx` para la primera carga.
4. Publicar el ETL y crear el job:
   - En SSMS: **Catálogos de Integration Services > Crear catálogo** (habilitar CLR).
   - En Visual Studio: clic derecho en el proyecto > **Deploy** a `localhost`, ruta `/SSISDB/BikeStores/BikeStoresETL`.
   - En SSMS: **Agente SQL Server > Trabajos > Nuevo trabajo** `ETL BikeStores`, con un paso de tipo **Paquete SQL Server Integration Services** que ejecute `\SSISDB\BikeStores\BikeStoresETL\Orquestador.dtsx` y una programación diaria a las 02:00.
5. Publicar el cubo:
   - Dar a la cuenta `NT Service\MSSQLServerOLAPService` un inicio de sesión en SQL Server con `db_datareader` sobre `BikeStoresDW`.
   - Abrir `BikeStoresCubo/BikeStoresCubo.slnx` y hacer **Deploy** a `localhost`.
6. Abrir `Dashboards/Dashboards_BikeStores.pbix` en Power BI Desktop y pulsar **Actualizar**. Si el servidor no es `localhost`: **Transformar datos > Configuración de origen de datos > Cambiar origen**.

## Estructura del proyecto

| Ruta | Contenido |
| --- | --- |
| `Scripts/CrearDW.sql` | Tablas del Data Warehouse y carga de DimDate. |
| `BikeStoresETL/` | Proyecto SSIS: paquetes Extract, Dim, Fact y el orquestador. |
| `BikeStoresCubo/` | Proyecto SSAS con el cubo y sus dimensiones. |
| `Dashboards/` | Dashboards de Ventas e Inventario en Power BI. |
