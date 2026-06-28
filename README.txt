Project 2 – Diagnose the Failure Twice
Student: Sai Spurthi
Student ID: F00634552
Tier Targeted: Hard
Repository Contents
Evidence
The evidence folder contains the original, unmodified incident files provided for the project:
* sample-incident.log
* sample-dmesg.log
* sample-ps.txt
* sample-iostat.txt
* sample-journal.log
Main Files
* REPORT.docx – Manual diagnosis, AI diagnosis, comparison, verified verdict, and AI usage.
* ai-transcript.txt – Complete AI prompt and response used for the diagnosis.
* SIZING.txt – Memory sizing analysis using the provided worksheet.
* MEMO.docx – AI autonomy recommendation for different incident types.
Starter Files
* ask_local_model.py
* model-server.service
* triage.sh
* triage.ps1
* vram_sizer.py
Verified Root Cause
The Linux kernel terminated the ollama process because the DeepSeek-7B FP16 model required more memory than the system could provide. The repeated service restarts created a crash loop because the underlying memory problem was not resolved.
Offending Log Line
"Out of memory: Killed process 8423 (ollama) total-vm:18402112kB, anon-rss:15994208kB..."
AI Usage
Model Used: Claude Sonnet
The AI was used only after completing the manual diagnosis. The AI helped summarize the evidence and explain the incident. Every quoted log line was verified against the original evidence before accepting the final diagnosis.
What I Learned
This project helped me understand how Linux incident diagnosis should begin with the original evidence instead of assumptions. By comparing my own diagnosis with the AI response, I learned that AI can speed up analysis, but the final responsibility for verifying evidence and approving corrective actions must remain with the system administrator.

