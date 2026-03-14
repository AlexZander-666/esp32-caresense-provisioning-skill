$lines = @(
    "CareSense four-node checklist",
    "=============================",
    "",
    "1. Use the 2 + 2 USB workflow.",
    "2. Flash and provision nodes 1 and 2 first.",
    "3. After provisioning, move nodes 1 and 2 to external power such as a charger or power bank.",
    "4. Flash and provision nodes 3 and 4.",
    "5. Bring all four boards online at the same time.",
    "6. Verify UDP arrives on 127.0.0.1:5005.",
    "7. Verify the UI stays connected to ws://127.0.0.1:3000/ws/sensing.",
    "8. Confirm source=esp32 before the live run.",
    "",
    "Field note:",
    "- When the host has only two USB data cables, provision in 2 + 2 batches.",
    "- Move provisioned boards to external power, then keep all four boards online together."
)

$lines | ForEach-Object { Write-Output $_ }
