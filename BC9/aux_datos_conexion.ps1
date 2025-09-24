#General Information
$company = "Company1"
$masterDataName = "masterData"
$publisher = "Publisher Company"
$versionInitial = 9
$versionSource = 14
$versionTarget = 25
$runtime = "13.0"
$publisherUpgrade = "act_upgrade"
$nameUpgrade = "table_migration_ext_v1"
$appMasterDataName = "$($publisher)_$($masterDataName)_$($versionTarget).0.0.0.app"
#Initial instance management port (Pre)
$initialMgtServicesPort = 9974
#Port for connecting the desktop client of the final instance (Task9)
$initialClientServicesPort = 9975
#Instance management port (Task5)
$mgtServicesPort = 9976
#Port for connecting the desktop client to the instance (Task5)
$clientServicesPort = 9977
#Final instance management port (Task9)
$finalMgtServicesPort = 9978
#Port for connecting the desktop client of the final instance (Task9)
$finalClientServicesPort = 9979

#txt2al path
$txt2alPath = "C:\Program Files (x86)\Microsoft Dynamics 365 Business Central\$($versionSource)0\RoleTailored Client\txt2al.exe"

#VS Code path
$vsCodeExePath = "C:\Users\PCUser\AppData\Local\Programs\Microsoft VS Code\Code.exe"

#finsql.exe paths
$finsql100 = "C:\Program Files (x86)\Microsoft Dynamics NAV\$($versionInitial)0\RoleTailored Client\finsql.exe"
$finsql140 = "C:\Program Files (x86)\Microsoft Dynamics 365 Business Central\$($versionSource)0\RoleTailored Client\finsql.exe"

#Path to BC9 partner license
$bc9PartnerLicense = "C:\BC13 (LIC) 01.01.2024.flf" 

#Path to BC14 partner license
$bc14PartnerLicense = "C:\BC14 (LIC) 01.01.2024.flf" 

#Path to BC24 partner license (Task 9)
$bc24PartnerLicense = "C:\BC25 (LIC) 01.01.2024.bclicense" 

#Path to the migration app (Task 9)
$migrationExtension = "C:\Repositorios\$company\BC\masterData\$appMasterDataName"

#System.app directory
$systemAppSourcePath = "C:\Program Files (x86)\Microsoft Dynamics 365 Business Central\$($versionTarget)0\AL Development Environment\System.app"

#Master Data Directory (If the technical migration has been completed before the data migration and is already available)
$Masterdata = "C:\Repositorios\$company\BC\masterData"

#ROOT Directory
$Root = "C:\Migracion de datos\$company"

#Directory of dependencies required to compile the master data
$alMSAppsDir = "$Root\Masterdata\Dependencias"

#Directory where standard tables will be exported
$stdTableDataOnlyDir = "C:\Temp\$company\stdTableDataOnly\"

#Directory where the modified tables will be exported
$modTableDataOnlyDir = "C:\Temp\$company\modTableDataOnly\"

#Directory where deltas will be generated
$deltaTableDataOnlyDir = "C:\Temp\$company\deltaTableDataOnly\"

#Directory where AL objects will be generated
$alTableDataOnlyDir = "C:\Temp\$company\$masterDataName\"

#Path to the directory where the tables should be exported
$bctablesonly = "C:\Temp\$company\bctablesonly\"

#Path to the directory where the tables should be exported
$bctablestxt = "$($bctablesonly)exportedbc-tables.txt"

#Path to the directory where the reference txt file should be saved
$referencebctablestxt = "C:\Temp\$company\reference-exportedbc-tables.txt"

#Directory in which to generate empty extensions
$emptyAppsFolder = "$Root\Extensiones vacias\"

#Directory of empty extension apps
$appsFolder = "$($emptyAppsFolder)apps\"

#Directory in which to generate migration extensions
$migrationDir = "$Root\Extensiones migracion\"

#Path to the Applications folder on the DVD (inside the target version DVD)
$dvdAppPath = "C:\Instalables\BC25\Dynamics.365.BC.25900.ES.DVD\applications"

#Path to Microsoft_System Application
$msSystemApplicationDir = "$($dvdAppPath)\system application\source\Microsoft_System Application.app"

#Path to Microsoft_Business Foundation
$msBusinessDir = "$($dvdAppPath)\BusinessFoundation\Source\Microsoft_Business Foundation.app"

#Path to Microsoft_Base Application
$msBaseApplicationDir = "$($dvdAppPath)\BaseApp\Source\Microsoft_Base Application.app"

#Path to Microsoft_Application
$msApplicationDir = "$($dvdAppPath)\Application\Source\Microsoft_Application.app"

#Ruta de la extension de migracion (V1)
$tableMigrationAppV1Path = "$migrationDir\table_migration_ext_v1"

#Ruta de la extension de migracion (V2)
$tableMigrationAppV2Path = "$migrationDir\table_migration_ext_v2"

#Ruta a la APP V1 de migracion (Task 10)
$migrationV1App = "$tableMigrationAppV1Path\$($publisherUpgrade)_$($nameUpgrade)_1.0.0.0.app"

#Ruta a la APP V2 de migracion (Task 10)
$migrationV2App = "$tableMigrationAppV2Path\$($publisherUpgrade)_$($nameUpgrade)_2.0.0.0.app"

#Path to Addins (Task 18)
$AddinsDir = "C:\Program Files\Microsoft Dynamics 365 Business Central\$($versionTarget)0\Service\Add-ins"

#Paths to the final versions of the apps
#NOTE: The order is strict, it must be: system app, base app, application, vertical, personalizations
$finalVersionApps = @("System Application", "Business Foundation", "Base Application", "Application", "masterData")

#Extensions to publish in the final BC service (Task 13)
$fromApps = @("$($appsFolder)Microsoft_System Application.app",
              "$($appsFolder)Microsoft_Business Foundation.app",
              "$($appsFolder)Microsoft_Base Application.app",
              "$($appsFolder)Microsoft_Application.app",
              "$($Root)\$($masterDataName)\$($appMasterDataName)")

#Connection details to the customer database NAV100
$initialDatabase = @{
    server = "PC0825"
    name = "Initial"
    instance = "PCNAV2012"
}
#Standard database connection details
$stdDatabase = @{
    server = "PC0825" 
    name = "BC14_Cronus"
    instance = "PCNAV2012"
}
#Connection details to the customer database
$modDatabase = @{
    server = "PC0825"
    name = "Client140"
    instance = "PCNAV2012"
}
#Connection details to the final customer database (Can be restored in another place)
$finalDatabase = @{
    server = "PC0825"
    name = "Company1BC"
    instance = "PCNAV2012"
}


#NAV instance to add
$NAVInstance = $company + "_TO_" + $versionSource
#Service name NAV100
$NAVService = "MicrosoftDynamicsNavServer$" + $NAVInstance
#BC instance to add
$BCInstance = $company + "_TO_" + $versionTarget
#Final BC instance to be added
$finalBCInstance = $company + "_" + $versionTarget

#Empty extension data required for migration
$extensionesVacias = @(
        @{ 
            "id" = "63ca2fa4-4f03-4f2b-a480-172fef340d3f"
            "name" = "System Application"
            "publisher" = "Microsoft"
            "version" = "14.0.0.0"
            "runtime" = "13.0"
            "target" = "OnPrem" },
        @{ 
            "id" = "f3552374-a1f2-4356-848e-196002525837"
            "name" = "Business Foundation"
            "publisher" = "Microsoft"
            "version" = "14.0.0.0"
            "runtime" = "13.0"
            "target" = "OnPrem" },
        @{ 
            "id" = "437dbf0e-84ff-417a-965d-ed2bb9650972"
            "name" = "Base Application"
            "publisher" = "Microsoft"
            "version" = "14.0.0.0"
            "runtime" = "13.0"
            "target" = "OnPrem" }
        @{ 
            "id" = $appJsonMasterData.id
            "name" = $appJsonMasterData.name
            "publisher" = $appJsonMasterData.publisher
            "version" = "14.0.0.0"
            "runtime" = "13.0"
            "target" = "OnPrem" }
)


                     #AS A GENERAL RULE, IT IS NOT NECESSARY TO MODIFY THE FOLLOWING VALUES

#Tenant on which to perform the upgrade
$tenant = "default"

#BAK path to be restored (Task 4)
$bakPath = ""

#Path to the BAK database once prepared (Task 4)
$initialBakPath = "F:\COPIAS\$($company)_V_$($versionInitial).BAK"

#Path to the BAK of the database once prepared (Task 3 BC10)
$finalBakPath = "F:\COPIAS\$($company)_V_$($versionSource).BAK"
#AppJson data for MasterData application
$appJsonMasterData = @{
    "id" = "22222222-3333-4444-5555-666666666666"
    "name" = $masterDataName
    "version" = "1.0.0.0"
    "publisher" = $publisher
    "runtime" = $runtime
    "target" = "OnPrem"
    "idRanges" = @(
        @{
            "from" = 1
            "to" = 1999999999
        }
    )
}

#AppJSON data for migration 
$migrationExtensionAppJson = @{
    "id" = "11111111-aaaa-2222-bbbb-333333333333"
    "name" = $nameUpgrade
    "publisher" = $publisherUpgrade
    "version" = "1.0.0.0"
    "idRanges" = @()
    "target" = "OnPrem"
    "platform" = "1.0.0.0"
    "runtime" = $runtime
}

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
$ErrorActionPreference = "Stop"