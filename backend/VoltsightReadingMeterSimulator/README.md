# VoltSight Meter Simulator

A console program that plays smart meters. Every 30 seconds it sends a reading for **every registered meter**. It needs no key and no list of meters.

**It starts by itself with the backend:** `dotnet run --project voltsight` in the `backend` folder. Do not start it a second time.

The full explanation (how it works, settings, problems) is in `backend/docs/Meter-Simulator-Guide.md`.

## Commands

In this folder, while the backend is running. Add `--Simulator:ServerUrl=http://localhost:7074` at the end when the backend uses port 7074, and `--no-build` after `dotnet run` when the simulator is already running.

| Command                             | What it does                                                        |
| ----------------------------------- | ------------------------------------------------------------------- |
| `dotnet run`                        | A reading every 30 seconds (only when the backend did not start it) |
| `dotnet run -- now`                 | Sends one reading for every meter now, then stops                   |
| `dotnet run -- replace <meterId> 5` | The meter was replaced; the new one starts at 5 kWh (FR-10)         |
