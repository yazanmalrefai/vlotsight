# VoltSight Meter Simulator

A console program that plays smart meters. For each meter it keeps a number (total kWh) that grows with a home's use, and sends it to the VoltSight API every hour (`POST /api/device/readings`, API contract Section 13A). The app never types readings.

## Start

1. Start the API (`backend/voltsight`).
2. In the app (or Scalar), open the meter and tap **Connect the simulator** (`POST /api/meters/{meterId}/device/key`). Copy the key: it is shown only once.
3. Copy `meters.example.json` to `meters.json` in this folder and fill in each meter:

| Field       | Meaning                                                                                           |
| ----------- | ------------------------------------------------------------------------------------------------- |
| `Name`      | Any unique name, shown in the console, e.g. `Home`                                                |
| `DeviceKey` | The key from step 2                                                                               |
| `StartKwh`  | The number of the first reading: the last reading shown in the app, or any number for a new meter |
| `Profile`   | `LOW` (about 150 kWh a month), `TYPICAL` (about 370) or `HIGH` (about 700)                        |

4. Run it in this folder:

| Command                                       | What it does                                                       |
| --------------------------------------------- | ------------------------------------------------------------------ |
| `dotnet run`                                  | Sends a reading for every meter at each interval, until Ctrl+C     |
| `dotnet run -- now`                           | Sends one reading for every meter now, then stops                  |
| `dotnet run -- replace Home 5`                | The meter "Home" was replaced; the new one starts at 5 kWh (FR-10) |
| `dotnet run -- --Simulator:IntervalMinutes=1` | A reading every minute, for a demo                                 |

`meters.json` is not committed: the keys are secret.

## Settings (`appsettings.json`)

| Setting           | Default                 | Meaning                                                                            |
| ----------------- | ----------------------- | ---------------------------------------------------------------------------------- |
| `ServerUrl`       | `http://localhost:5254` | The address of the API                                                             |
| `IntervalMinutes` | `60`                    | Minutes between readings (1 to 60). The kWh still follow the real time that passed |
| `MaxCatchUpHours` | `168`                   | After being off, missed readings are sent for at most this many hours              |
| `StateFile`       | (empty)                 | The meters' memory. Empty: `%LOCALAPPDATA%\VoltSightMeterSimulator\state.json`     |

## How it behaves

- **Use:** hour by hour in Jordan time: low at night, a morning peak, the most in the evening; 15 % more in Dec–Feb and Jul–Aug, 10 % more on Friday and Saturday, ±15 % noise. The day totals match the demo history of the API.
- **Fixed times:** readings at full hours (with 15 minutes also at :15, :30 and :45).
- **Memory:** each meter remembers its number and its unsent readings. A reading that could not be sent is sent again later with the same number and time, so nothing is counted twice.
- **Off for a while:** the missed readings are sent at once (at most 500 a request).
- **Errors:** a wrong or replaced key (401) or a refused reading stops that meter and the console says what to do. No connection, a server error or too many requests: the readings are kept and tried again after a minute.

## Code

| Folder        | Content                                                                      |
| ------------- | ---------------------------------------------------------------------------- |
| `Interfaces/` | `IClock`, `IUsageModel`, `IStateStore`, `IReadingSender`, `IMeterSimulator`  |
| `Services/`   | Their classes, the schedule and `SimulatorWorker` (the loop of `dotnet run`) |
| `Options/`    | The settings, checked when the program starts                                |
| `Models/`     | The memory of a meter, a reading, the answer of the API and the command line |

It talks to the backend only over HTTP and uses none of its projects.
