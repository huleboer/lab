# n8n

`triage.json`: a workflow. A webhook receives a ticket, a local model sorts it as JSON, a plain
`If` decides, and the answer goes back. Import it in the n8n web UI (new workflow > ... menu >
Import from file), publish it, and test it:

    curl -s http://localhost:5678/webhook/triage -H 'Content-Type: application/json' \
        -d '{"text":"Nobody in the Oslo office can log in since 08:00"}'
