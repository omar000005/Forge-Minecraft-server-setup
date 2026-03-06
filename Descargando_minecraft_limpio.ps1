Write-Host "Buenas empezare descargando e instalando el server Forge"
$direccion_actual = $HOME 
Write-Host $direccion_actual  
$direccion_nueva="$direccion_actual\Downloads"
if (Test-Path $direccion_nueva){
    Write-Host Existe Carpeta Downloads
    if(-not (Test-Path $direccion_nueva\Forge)){
        New-Item -Path $direccion_nueva\Forge -ItemType Directory
    }else{
        Write-Host Ya existe la carpeta Forge
    }
}else{
    Write-Host No Existe
    exit
}
Set-Location $direccion_nueva\Forge 
(Invoke-WebRequest -Uri "https://files.minecraftforge.net/net/minecraftforge/forge/" -UseBasicParsing).Links.Href > guardados.txt
Select-String -Path "guardados.txt" -Pattern 'url=(.*?).jar' -AllMatches | ForEach-Object {
    $_.Matches.Groups[1].Value+".jar"
} > Filtrado_jar.txt 
$descargar = Get-Content "Filtrado_jar.txt" | Select-Object -Skip 1 -First 1
Invoke-WebRequest -Uri "$descargar" -OutFile "$direccion_nueva\Forge\Forge_server.jar"
# Download complete
Write-Host "Descarga finalizada."
Start-Process -FilePath Forge_server.jar
$init_servidor = "$direccion_nueva\Forge\run.bat"
while (-not (Test-Path $init_servidor)) {
    Write-Host "Archivo no encontrado. Esperando 5 segundos mas..."
    Start-Sleep -Seconds 5
}
Start-Sleep -Seconds 20
Write-Host "Archivo encontrado! Continuando..."
Start-Process -FilePath run.bat
Start-Sleep -Seconds 9
Stop-Process -Name cmd

#Cargando propiedades al servidor
(Get-Content eula.txt).Replace('false', 'true') | Set-Content eula.txt
$archivo=(Get-ChildItem | Where-Object Name -match '^forge-.*\.jar$').Name 
Write-Host $archivo

Start-Process -FilePath $archivo
Write-Host "Creando carpetas properties"
Start-Sleep -Seconds 15
Stop-Process -Name javaw

Add-Content -Path user_jvm_args.txt -Value "`n-Xms20G -Xmx20G -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:+AlwaysPreTouch -XX:G1NewSizePercent=40 -XX:G1MaxNewSizePercent=50 -XX:G1HeapRegionSize=16M -XX:G1ReservePercent=15 -XX:G1HeapWastePercent=5 -XX:G1MixedGCCountTarget=4 -XX:InitiatingHeapOccupancyPercent=20 -XX:G1MixedGCLiveThresholdPercent=90 -XX:G1RSetUpdatingPauseTimePercent=5 -XX:SurvivorRatio=32 -XX:+PerfDisableSharedMem -XX:MaxTenuringThreshold=1"

(Get-Content server.properties).Replace('A Minecraft Server', '§1P§2i§3n§4c§5h§6e§7s §9A§an§bc§ci§da§en§fo§1s §kJauria') | Set-Content server.properties
(Get-Content server.properties).Replace('level-name=world', 'level-name=mundo_server') | Set-Content server.properties
(Get-Content server.properties).Replace('=easy', '=normal') | Set-Content server.properties
(Get-Content server.properties).Replace('max-players=20', 'max-players=40') | Set-Content server.properties 
(Get-Content server.properties).Replace('enforce-secure-profile=true', 'enforce-secure-profile=false') | Set-Content server.properties
(Get-Content server.properties).Replace('max-tick-time=60000', 'max-tick-time=140000') | Set-Content server.properties
(Get-Content server.properties).Replace('network-compression-threshold=256', 'network-compression-threshold=512') | Set-Content server.properties
(Get-Content server.properties).Replace('region-file-compression=deflate', 'region-file-compression=lz4') | Set-Content server.properties
(Get-Content server.properties).Replace('view-distance=10', 'view-distance=8') | Set-Content server.properties
(Get-Content server.properties).Replace('simulation-distance=10', 'simulation-distance=5') | Set-Content server.properties
#(Get-Content server.properties).Replace('log-ips=true', 'log-ips=false') | Set-Content server.properties
(Get-Content server.properties).Replace('player-idle-timeout=0', 'player-idle-timeout=3') | Set-Content server.properties
(Get-Content server.properties).Replace('server-port=25565', 'server-port=65456') | Set-Content server.properties
(Get-Content server.properties).Replace('query.port=25565', 'query.port=65456') | Set-Content server.properties
(Get-Content server.properties).Replace('rcon.port=25575', 'rcon.port=65456') | Set-Content server.properties
Add-Content -Path server.properties -Value "`nallow-nether=true`npvp=true`nspawn-monsters=true`nenable-command-block=false"

$version=[regex]::Match($archivo, 'forge-(.*?)-shim\.jar').Groups[1].Value
Add-Content -Path "$direccion_nueva\Forge\libraries\net\minecraftforge\forge\$version\win_args.txt" -Value "nogui"
Start-Process -FilePath run.bat
Write-Host $version
