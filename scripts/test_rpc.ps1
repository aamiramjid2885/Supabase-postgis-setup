# PowerShell script to test RPC function
$SUPABASE_URL = "https://osebahkzfsamqjmmyojg.supabase.co"
$SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9zZWJhaGt6ZnNhbXFqbW15b2pnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY1Nzg1MTUsImV4cCI6MjA3MjE1NDUxNX0.0bUNWgJZQAEXjWHIuX38YXGkdY89ItRLRELd567Cs3Q"

$headers = @{
    "apikey" = $SUPABASE_ANON_KEY
    "Authorization" = "Bearer $SUPABASE_ANON_KEY"
    "Content-Type" = "application/json"
}

$body = '{"lat": 51.5074, "lng": -0.1278, "radius_km": 50}'

Write-Host "Testing RPC: nearby events " -ForegroundColor Green

try {
    $response = Invoke-RestMethod -Uri "$SUPABASE_URL/rest/v1/rpc/rpc_nearby_events" -Method Post -Headers $headers -Body $body
    $response | ConvertTo-Json -Depth 10 | Write-Host
    Write-Host "RPC test successful!" -ForegroundColor Green
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}
