# Petit serveur web local pour la plateforme d'inscription simulée (TP InscriBot)
# Sert les fichiers de ce dossier sur http://localhost:8080/ - fermer la fenêtre pour arrêter.
$port = 8080
$root = (Resolve-Path $PSScriptRoot).Path
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
try { $listener.Start() } catch {
    Write-Host "Impossible d'ouvrir le port $port (déjà utilisé ?). Modifiez `$port dans ce script et UrlPlateforme dans Config.xlsx." -ForegroundColor Red
    Read-Host "Entrée pour fermer"; exit 1
}
Write-Host "Plateforme disponible sur http://localhost:$port/index.html" -ForegroundColor Green
Write-Host "Laissez cette fenêtre ouverte pendant l'exécution du robot. Fermez-la pour arrêter le serveur."
while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    try {
        $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
        if ($rel -eq '') { $rel = 'index.html' }
        $file = [IO.Path]::GetFullPath((Join-Path $root $rel))
        if ($file.StartsWith($root) -and (Test-Path $file -PathType Leaf)) {
            $bytes = [IO.File]::ReadAllBytes($file)
            if ($file.EndsWith('.html')) { $ctx.Response.ContentType = 'text/html; charset=utf-8' }
            $ctx.Response.ContentLength64 = $bytes.Length
            $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else { $ctx.Response.StatusCode = 404 }
    } finally { $ctx.Response.Close() }
}
