# Proyecto 3 BI - BikeStores

Solución de BI sobre la base BikeStores: ETL con SSIS, Data Warehouse, cubo y dashboards en Power BI.

## Requisitos

- SQL Server 2022 (Database Engine, Integration Services, Analysis Services multidimensional)
- SSMS
- Visual Studio 2022 con las extensiones de SSIS y Analysis Services
- Power BI Desktop

## Bases de datos

| Base | Uso |
|---|---|
| BikeStores | Origen |
| BikeStoresStage | Copia de las tablas del origen |
| BikeStoresDW | Data Warehouse |

## Orden de ejecución

1. Crear las bases `BikeStores`, `BikeStoresStage` y `BikeStoresDW`, y cargar BikeStores con sus scripts oficiales.
2. Ejecutar `Scripts/CrearDW.sql` para crear las tablas del DW y llenar DimDate.
3. Ejecutar el paquete `Orquestador.dtsx`, que corre en orden:
   - **Extract**: copia las 9 tablas al Stage.
   - **Dimensiones**: Dim Product, Dim Store, Dim Order (SCD1) y Dim Customer, Dim Staff (SCD2).
   - **Hechos**: Fact Sales y Fact Inventory.

## Publicación y job

1. En SSMS: clic derecho en **Catálogos de Integration Services > Crear catálogo** (habilitar CLR).
2. En Visual Studio: clic derecho en el proyecto > **Deploy** a `localhost`, ruta `/SSISDB/BikeStores/BikeStoresETL`.
3. En SSMS: **Agente SQL Server > Trabajos > Nuevo trabajo**, llamado `ETL BikeStores`:
   - **Pasos > Nuevo**: tipo **Paquete SQL Server Integration Services**, origen **Catálogo de SSIS**, servidor `localhost`, paquete `\SSISDB\BikeStores\BikeStoresETL\Orquestador.dtsx`.
   - **Programaciones > Nueva**: periódica, diaria, a las 02:00.
4. Para probarlo: clic derecho en el job > **Iniciar trabajo en el paso**.
